# docker-samba

[![Build & Test](https://github.com)](https://github.com)
[![License: MIT](https://shields.io)](https://opensource.org)
[![Docker Pulls](https://shields.io)](https://hub.docker.com/r/bksolutions/samba)


Lightweight, multi-architecture Docker container for providing SMB/CIFS network shares using Samba.

> **Disclaimer:** This is an unofficial community image and is not affiliated with or endorsed by the official Samba team.

## Features
* Easy configuration of users and shares via environment variables or custom `smb.conf`
* Support for modern SMB protocols (SMB2 / SMB3)
* Multi-architecture support (`linux/amd64`, `linux/arm64`, `linux/arm/v7`)

## Quick Start

### Using Docker Compose (Recommended)
```yaml
services:
  samba:
    image: bksolutions/samba:latest
    container_name: samba
    restart: unless-stopped
    ports:
      - "139:139"
      - "445:445"
    environment:
      - USER=smbuser
      - PASS=secretpassword
      - SHARE_NAME=data
    volumes:
      - ./data:/shares/data
```

### Using `docker run`
```bash
docker run -d \
  --name samba \
  -p 139:139 \
  -p 445:445 \
  -e USER=smbuser \
  -e PASS=secretpassword \
  -v /path/to/data:/shares/data \
  bksolutions/samba:latest
```

## Configuration

| Variable | Default | Description |
| :--- | :--- | :--- |
| `USER` | `samba` | Username for SMB authentication |
| `PASS` | – | Password for the SMB user |
| `UID` / `GID` | `1000` | User and group ID for host file permissions |

## License & Legal
* The files in this repository (Dockerfile, entrypoint scripts, documentation) are licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.
* **Samba** itself is free software distributed under the **GNU General Public License v3 (GPLv3)**.
