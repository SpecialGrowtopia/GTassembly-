# GTassembly

GTassembly is a GTPS server source made for speed and low usage.

This is still experimental, but working. Open for PR!

![GTassembly running in the game](screenshot.png)

## How to run it

### 1. Install

- 64-bit Windows
- [MSYS2](https://www.msys2.org), in `C:\msys64`
- [MariaDB](https://mariadb.org/download/)
- Growtopia (tested with 5.63)

Open **MSYS2 UCRT64** from the Start menu and run this. Paste with Shift+Insert, Ctrl+V does not work there.

```sh
pacman -S --needed make mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-openssl
```

### 2. Build

Download this repo and extract it. Then run this in the same window, with your own path. `D:\GTassembly` is written as `/d/GTassembly`.

```sh
cd "/d/GTassembly/Windows"
make -j4
```

### 3. Add items.dat

Join the official Growtopia server once, so the game downloads `items.dat`. Then copy it from `%LOCALAPPDATA%\Growtopia\cache` to `Windows\Graphic-Cache` in this repo.

### 4. Make a certificate

The game only accepts a certificate that Windows trusts. Run this in the same MSYS2 window and click **Yes** when Windows asks.

```sh
openssl req -x509 -newkey rsa:2048 -nodes -days 825 -subj "//CN=GTassembly" -addext "basicConstraints=critical,CA:FALSE" -addext "extendedKeyUsage=serverAuth" -addext "subjectAltName=DNS:www.growtopia1.com,DNS:www.growtopia2.com" -keyout Https/private-key.pem -out Https/certificate.pem
certutil -user -addstore Root Https/certificate.pem
```

Never share `Https/private-key.pem`.

### 5. Edit the hosts file

Run Notepad as administrator. In **File > Open**, type `C:\Windows\System32\drivers\etc\hosts`, then add these lines and save:

```text
127.0.0.1 www.growtopia1.com
127.0.0.1 www.growtopia2.com
```

Remove these lines to play on the official server again.

### 6. Start

1. Open `mulai.bat` in the `Windows` folder. It makes `settings.txt` and shows a database error. This is normal, close the window.
2. In `settings.txt`, write your MariaDB `root` password after `database_password|`.
3. Open `mulai.bat` again. The server is running when you see `Player records are ready`.

If it does not start, the window shows why.

### 7. Play

Open Growtopia, type a new GrowID and password, then click **I'm new here**.

To stop the server, press Ctrl+C once in its window and wait for `Closed. Everything is saved.`
