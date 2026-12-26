#!/usr/bin/env bash
# Please read README about this script if you dont understand what is the purpose of this bash script
# Script #3 in README 

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/run-sh"
LAUNCH_DIR="$PWD"

DIR_PATH=""
LANG_CHOICE=""
FILE_NAME=""

# ---------- Helpers ----------

# Read into the named variable; exit cleanly on Ctrl+D
ask() {
    local prompt="$1" var="$2"
    read -rp "$prompt" "$var" || { echo; exit 1; }
}

confirm() {
    local answer
    while true; do
        ask "$1 [y/n]: " answer
        case "${answer,,}" in
            y|yes) return 0 ;;
            n|no)  return 1 ;;
            *)     echo "Please type y or n." ;;
        esac
    done
}

lang_name() {
    case $1 in
        1) echo "C" ;;
        2) echo "C++" ;;
        3) echo "Python" ;;
        4) echo "Java" ;;
    esac
}

has() { command -v "$1" >/dev/null 2>&1; }

# ---------- Remember the last run (per directory) ----------

state_file() {
    local sum
    sum=$(printf '%s' "$1" | cksum)
    echo "$STATE_DIR/${sum%% *}"
}

save_state() {
    mkdir -p "$STATE_DIR" 2>/dev/null || return 0
    local key
    # Saved under both the folder you launched from and the source folder
    for key in "$LAUNCH_DIR" "$DIR_PATH"; do
        printf '%s\n' "$key" "$DIR_PATH" "$LANG_CHOICE" "$FILE_NAME" > "$(state_file "$key")"
    done
}

load_state() {
    local file key
    file=$(state_file "$LAUNCH_DIR")
    [ -f "$file" ] || return 1
    {
        read -r key
        read -r DIR_PATH
        read -r LANG_CHOICE
        read -r FILE_NAME
    } < "$file"
    [ "$key" = "$LAUNCH_DIR" ] && [ -f "$DIR_PATH/$FILE_NAME" ]
}

# ---------- Step 1: directory ----------

choose_directory() {
    local input
    while true; do
        echo
        read -e -rp "Enter the source directory (. for current): " input || exit 1

        # Strip surrounding quotes, then expand a leading ~ (no eval: it can run commands)
        input="${input#[\'\"]}"
        input="${input%[\'\"]}"
        case $input in
            "~")   input="$HOME" ;;
            "~/"*) input="$HOME/${input#??}" ;;
        esac

        if [ -n "$input" ] && [ -d "$input" ]; then
            DIR_PATH=$(cd -- "$input" && pwd) && return
        fi
        echo "Error: Directory '$input' does not exist or cannot be opened."
    done
}

# ---------- Step 2: language ----------

choose_language() {
    echo -e "\nSelect Language:"
    echo "  1) C"
    echo "  2) C++"
    echo "  3) Python"
    echo "  4) Java"
    echo "  q) Quit"
    while true; do
        ask "Enter choice (1-4 or q): " LANG_CHOICE
        case $LANG_CHOICE in
            [1-4]) return ;;
            q|Q)   exit 0 ;;
            *)     echo "Invalid selection." ;;
        esac
    done
}

# ---------- Step 3: compiler check / install ----------

compiler_installed() {
    case $1 in
        1) has gcc || has clang ;;
        2) has g++ || has clang++ ;;
        3) has python3 ;;
        4) has javac && has java && javac -version >/dev/null 2>&1 ;;
    esac
}

as_root() {
    if [ "$EUID" -eq 0 ]; then "$@"
    elif has sudo; then sudo "$@"
    elif has doas; then doas "$@"
    else
        echo "Error: need root access, but neither sudo nor doas was found."
        return 1
    fi
}

install_compiler() {
    local lang=$1 pm="" p pkg
    local -a install candidates

    for p in apt-get dnf yum pacman zypper apk xbps-install; do
        if has "$p"; then pm=$p; break; fi
    done

    # Each candidate is one set of packages; they are tried in order
    case $pm in
        apt-get)
            install=(apt-get install -y)
            case $lang in
                1) candidates=("gcc libc6-dev") ;;
                2) candidates=("g++") ;;
                3) candidates=("python3") ;;
                4) candidates=("default-jdk") ;;
            esac
            as_root apt-get update ;;
        dnf|yum)
            install=("$pm" install -y)
            case $lang in
                1) candidates=("gcc") ;;
                2) candidates=("gcc-c++") ;;
                3) candidates=("python3") ;;
                4) candidates=("java-latest-openjdk-devel" "java-21-openjdk-devel" "java-17-openjdk-devel") ;;
            esac ;;
        pacman)
            install=(pacman -S --needed --noconfirm)
            case $lang in
                1|2) candidates=("gcc") ;;
                3)   candidates=("python") ;;
                4)   candidates=("jdk-openjdk") ;;
            esac ;;
        zypper)
            install=(zypper --non-interactive install)
            case $lang in
                1) candidates=("gcc") ;;
                2) candidates=("gcc-c++") ;;
                3) candidates=("python3") ;;
                4) candidates=("java-21-openjdk-devel" "java-17-openjdk-devel") ;;
            esac ;;
        apk)
            install=(apk add)
            case $lang in
                1) candidates=("gcc musl-dev") ;;
                2) candidates=("g++") ;;
                3) candidates=("python3") ;;
                4) candidates=("openjdk21" "openjdk17") ;;
            esac ;;
        xbps-install)
            install=(xbps-install -Sy)
            case $lang in
                1|2) candidates=("gcc") ;;
                3)   candidates=("python3") ;;
                4)   candidates=("openjdk21" "openjdk17") ;;
            esac ;;
        *)
            echo "Unsupported package manager. Please install it manually."
            return 1 ;;
    esac

    for pkg in "${candidates[@]}"; do
        # $pkg is left unquoted on purpose: it may hold several package names
        as_root "${install[@]}" $pkg && break
    done

    hash -r
    compiler_installed "$lang"
}

ensure_compiler() {
    local name
    name=$(lang_name "$1")

    if compiler_installed "$1"; then
        echo "$name compiler/interpreter found."
        return 0
    fi

    echo "$name compiler/interpreter is NOT installed."
    confirm "Do you want to install it now?" || return 1

    if install_compiler "$1"; then
        echo "Installation successful."
        return 0
    fi
    echo "Installation failed."
    return 1
}

# ---------- Step 4: pick a source file ----------

choose_file() {
    local -a patterns files
    local i choice

    case $LANG_CHOICE in
        1) patterns=(c) ;;
        2) patterns=(cpp cc cxx) ;;
        3) patterns=(py) ;;
        4) patterns=(java) ;;
    esac

    shopt -s nullglob
    for i in "${patterns[@]}"; do
        files+=("$DIR_PATH"/*."$i")
    done
    shopt -u nullglob

    if [ ${#files[@]} -eq 0 ]; then
        echo "No $(lang_name "$LANG_CHOICE") source files found in $DIR_PATH"
        return 1
    fi

    echo -e "\nSource files in $DIR_PATH:"
    for i in "${!files[@]}"; do
        echo "  $((i + 1))) ${files[i]##*/}"
    done
    echo "  b) Back"

    while true; do
        ask "Choose a file: " choice
        case $choice in
            b|B) return 1 ;;
        esac
        if [[ $choice =~ ^[1-9][0-9]{0,5}$ ]] && ((choice <= ${#files[@]})); then
            FILE_NAME="${files[choice - 1]##*/}"
            return 0
        fi
        echo "Invalid selection."
    done
}

# ---------- Compile and run ----------

banner() { echo -e "----------------------------------------\n"; }

compile_and_run() {
    local compiler out pkg root pkg_dir class build status

    cd -- "$DIR_PATH" || exit 1
    echo -e "\n----------------------------------------"

    case $LANG_CHOICE in
        1|2)
            if [ "$LANG_CHOICE" = 1 ]; then
                compiler=gcc; has gcc || compiler=clang
            else
                compiler=g++; has g++ || compiler=clang++
            fi
            out="${FILE_NAME%.*}.out"

            echo "Compiling $FILE_NAME with $compiler..."
            # -lm links the math library (sqrt, pow, ...)
            if "$compiler" -Wall "./$FILE_NAME" -o "./$out" -lm; then
                echo "Compilation successful. Running..."
                banner
                "./$out"
            else
                echo "Compilation failed."
                return 1
            fi
            ;;
        3)
            echo "Executing $FILE_NAME with python3..."
            banner
            python3 "./$FILE_NAME"
            ;;
        4)
            class="${FILE_NAME%.java}"
            pkg=$(sed -nE 's/^[[:space:]]*package[[:space:]]+([A-Za-z0-9_.]+)[[:space:]]*;.*/\1/p' "./$FILE_NAME" | head -n 1)

            # For package a.b, the source root is the folder that contains a/b
            root="$DIR_PATH"
            if [ -n "$pkg" ]; then
                pkg_dir="/${pkg//.//}"
                root="${DIR_PATH%"$pkg_dir"}"
                class="$pkg.$class"
            fi

            # Build in a temp folder so no .class files clutter your project
            build=$(mktemp -d) || return 1

            echo "Compiling $FILE_NAME with javac..."
            if javac -d "$build" -sourcepath "${root:-/}" "./$FILE_NAME"; then
                echo "Compilation successful. Running..."
                banner
                java -cp "$build:${root:-/}" "$class"
                status=$?
            else
                echo "Compilation failed."
                status=1
            fi
            rm -rf -- "$build"
            return "$status"
            ;;
    esac
}

# ---------- Main ----------

# Step 5: offer to re-run the last file used in this directory
if load_state; then
    echo "Last run here: $FILE_NAME ($(lang_name "$LANG_CHOICE")) in $DIR_PATH"
    if confirm "Run the same file again?" && ensure_compiler "$LANG_CHOICE"; then
        compile_and_run
        exit
    fi
fi

choose_directory

while true; do
    choose_language
    ensure_compiler "$LANG_CHOICE" || continue
    choose_file && break
done

save_state    # saved before compiling, so a failed build can be re-run after fixing
compile_and_run
