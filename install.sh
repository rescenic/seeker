#!/usr/bin/env bash

LOG_DIR=$PWD/logs
DB_DIR=$PWD/db
ILOG=$LOG_DIR/install.log

mkdir -p $LOG_DIR $DB_DIR

status_check() {
    if [ $? -eq 0 ]
    then
        echo -e "$1 - Installed"
    else
        echo -e "$1 - Failed!"
    fi
}

debian_install() {
    echo -e '=====================\nINSTALLING FOR DEBIAN\n=====================\n' > "$ILOG"

    pkgs="python3 python3-pip python3-requests python3-packaging python3-psutil php"

    install_cmd() {
        echo -ne '$1\r'
        sudo apt -y install $1 &>> "$ILOG"
        status_check $1
        echo -e '\n--------------------\n' >> "$ILOG"
    }

    for pkg_name in $pkgs; do
        install_cmd $pkg_name
    done
}

fedora_install() {
    echo -e '=====================\nINSTALLING FOR FEDORA\n=====================\n' > "$ILOG"

    pkgs="python3 python3-pip python3-requests python3-packaging python3-psutil php"

    install_cmd() {
        echo -ne "$1\r"
        sudo dnf install $1 -y &>> "$ILOG"
        status_check $1
        echo -e '\n--------------------\n' >> "$ILOG"
    }

    for pkg_name in $pkgs; do
        install_cmd $pkg_name
    done
}

termux_install() {
    echo -e '=====================\nINSTALLING FOR TERMUX\n=====================\n' > "$ILOG"

    pkgs="python php"
    pip_pkgs="requests packaging psutil"

    install_cmd() {
        echo -ne "$1\r"
        apt -y install $1 &>> "$ILOG"
        status_check $1
        echo -e '\n--------------------\n' >> "$ILOG"
    }

    install_pip() {
        echo -ne "$1\r"
        pip install -U $1 &>> "$ILOG"
        status_check $1
        echo -e '\n--------------------\n' >> "$ILOG"
    }

    for pkg_name in $pkgs; do
        install_cmd $pkg_name
    done

    for pkg_name in $pip_pkgs; do
        install_pip $pkg_name
    done
}

arch_install() {
    echo -e '=========================\nINSTALLING FOR ARCH LINUX\n=========================\n' > "$ILOG"

    install_cmd() {
        echo -ne "$1\r"
        yes | sudo pacman -S $1 --needed &>> "$ILOG"
        status_check $1
        echo -e '\n--------------------\n' >> "$ILOG"
    }

    pkgs="python3 python-pip python-requests python-packaging python-psutil php"

    for pkg_name in $pkgs; do
        install_cmd $pkg_name
    done
}

windows_install() {
    echo -e '======================\nINSTALLING FOR WINDOWS\n======================\n' > "$ILOG"
    echo -e '[!] Detected Windows (Git Bash / MSYS environment)\n'

    # Resolve a working Python command
    PY=""
    for cand in python python3 py; do
        if command -v "$cand" &>/dev/null; then
            PY="$cand"
            break
        fi
    done

    if [ -z "$PY" ]; then
        echo -e '[-] Python not found on PATH.'
        echo -e '    Install from https://www.python.org/downloads/windows/'
        echo -e '    or run:  winget install Python.Python.3.12'
        echo -e '    Make sure "Add python.exe to PATH" is enabled during setup.\n'
    else
        echo -e "[+] Python found : $($PY --version 2>&1)"
    fi

    # PHP is required for Seeker's built-in web server
    if command -v php &>/dev/null; then
        echo -e "[+] PHP found    : $(php --version 2>&1 | head -n 1)"
    else
        echo -e '[-] PHP not found on PATH.'
        echo -e '    Install from https://windows.php.net/download/'
        echo -e '    or run:  winget install PHP.PHP'
        echo -e '    then add the PHP folder to your PATH.\n'
    fi

    # Install Python dependencies via pip
    if [ -n "$PY" ]; then
        pip_pkgs="requests packaging psutil"
        for pkg_name in $pip_pkgs; do
            echo -ne "$pkg_name\r"
            "$PY" -m pip install -U "$pkg_name" &>> "$ILOG"
            status_check "$pkg_name"
            echo -e '\n--------------------\n' >> "$ILOG"
        done
    fi
}

echo -e '[!] Installing Dependencies...\n'

case "$(uname -s 2>/dev/null)" in
    MINGW*|MSYS*|CYGWIN*) IS_WINDOWS=1 ;;
    *) IS_WINDOWS=0 ;;
esac

if [ "$IS_WINDOWS" -eq 1 ] || [ "${OS}" = "Windows_NT" ]; then
    windows_install
elif [ -f '/etc/arch-release' ]; then
    arch_install
elif [ -f '/etc/fedora-release' ]; then
    fedora_install
else
    if [ -z "${TERMUX_VERSION}" ]; then
        debian_install
    else
        termux_install
    fi
fi

echo -e '=========\nCOMPLETED\n=========\n' >> "$ILOG"

echo -e '\n[+] Log Saved :' "$ILOG"
