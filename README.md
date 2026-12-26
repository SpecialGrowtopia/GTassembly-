# GTassembly

![Assembly](https://img.shields.io/badge/Assembly-x86--64-6E4C13?style=for-the-badge) ![Windows and Linux](https://img.shields.io/badge/Windows_%7C_Linux-supported-2ea44f?style=for-the-badge) ![Experimental](https://img.shields.io/badge/status-experimental-orange?style=for-the-badge) ![PRs welcome](https://img.shields.io/badge/PRs-welcome-blueviolet?style=for-the-badge)

GTassembly is a GTPS server source made for speed and low usage.

This is still experimental, but working. Open for PR!

![GTassembly running in the game](screenshot.png)

## Localhost

1. Download and install [MSYS2](https://www.msys2.org), [MariaDB](https://mariadb.org/download/) and Growtopia.

2. Download this repo and extract it to `D:\GTassembly`.

3. Open **MSYS2 UCRT64** and run (paste with Shift+Insert):

```sh
pacman -S --needed make mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-openssl
cd "/d/GTassembly/Windows"
make -j4
```

4. Run this too, then click **Yes**:

```sh
openssl req -x509 -newkey rsa:2048 -nodes -days 825 -subj "//CN=GTassembly" -addext "basicConstraints=critical,CA:FALSE" -addext "extendedKeyUsage=serverAuth" -addext "subjectAltName=DNS:www.growtopia1.com,DNS:www.growtopia2.com" -keyout Https/private-key.pem -out Https/certificate.pem
certutil -user -addstore Root Https/certificate.pem
```

5. Join the official Growtopia server once, then copy `items.dat` from `%LOCALAPPDATA%\Growtopia\cache` to `Windows\Graphic-Cache`.

6. Open Notepad as administrator, open `C:\Windows\System32\drivers\etc\hosts` and add:

```text
127.0.0.1 www.growtopia1.com
127.0.0.1 www.growtopia2.com
```

7. Run `mulai.bat` once. It stops with a database error and makes `settings.txt`.

8. Open `settings.txt` and write your MariaDB password after `database_password|`.

9. Run `mulai.bat` again and wait for `Player records are ready`.

10. Open Growtopia, type a new GrowID and password, click **I'm new here**.

Stop the server with Ctrl+C. Never share `Https/private-key.pem`.

## Production

On your Ubuntu VPS:

1. Install:

```sh
sudo apt update && sudo apt install git gcc make libssl-dev libmariadb-dev mariadb-server
```

2. Build (run `setcap` again after every `make`):

```sh
git clone https://github.com/SpecialGrowtopia/GTassembly-.git
cd GTassembly-/Linux
make -j4
sudo setcap cap_net_bind_service=+ep gtassembly
```

3. Make a database user, with your own password:

```sh
sudo mariadb -e "GRANT ALL ON gtassembly.* TO gtassembly@localhost IDENTIFIED BY 'your-password'"
```

4. Make a certificate:

```sh
openssl req -x509 -newkey rsa:2048 -nodes -days 825 -subj "/CN=GTassembly" -addext "basicConstraints=critical,CA:FALSE" -addext "extendedKeyUsage=serverAuth" -addext "subjectAltName=DNS:www.growtopia1.com,DNS:www.growtopia2.com" -keyout Https/private-key.pem -out Https/certificate.pem
```

5. Open UDP port 17091 and TCP port 443 in your firewall.

On your Windows PC:

6. Join the official Growtopia server once, then run in Command Prompt and click **Yes**:

```bat
scp "%LOCALAPPDATA%\Growtopia\cache\items.dat" user@your-server-ip:GTassembly-/Linux/Graphic-Cache
scp user@your-server-ip:GTassembly-/Linux/Https/certificate.pem .
certutil -user -addstore Root certificate.pem
```

7. Open Notepad as administrator, open `C:\Windows\System32\drivers\etc\hosts`, remove the `127.0.0.1 www.growtopia` lines and add:

```text
your-server-ip www.growtopia1.com
your-server-ip www.growtopia2.com
```

On your VPS again:

8. Run `./gtassembly` once. It stops with a database error and makes `settings.txt`.

9. Run `nano settings.txt` and change:

```text
address|your-server-ip
database_user|gtassembly
database_password|your-password
```

10. Run `nohup ./gtassembly &`, then `tail -f server.log` and wait for `Player records are ready`.

11. Open Growtopia, type a new GrowID and password, click **I'm new here**.

Stop the server with `pkill gtassembly`. Other players need `certificate.pem`, the `certutil` line and step 7. Never share `Https/private-key.pem`.

Note: I think you need a domain and other things to run a server so others can join. Good luck!
