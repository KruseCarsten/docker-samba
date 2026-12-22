# Docker - Samba

[![Docker Image Size](https://badgen.net/docker/size/bksolutions/holdingnuts?icon=docker&label=image%20size)](https://hub.docker.com/r/bksolutions/samba/)
[![Docker Pulls](https://badgen.net/docker/pulls/bksolutions/holdingnuts?icon=docker&label=pulls)](https://hub.docker.com/r/bksolutions/samba/)
[![Docker Stars](https://badgen.net/docker/stars/bksolutions/holdingnuts?icon=docker&label=stars)](https://hub.docker.com/r/bksolutions/samba/)

![Github stars](https://badgen.net/github/stars/KruseCarsten/docker-samba?icon=github&label=stars)
![Github forks](https://badgen.net/github/forks/KruseCarsten/docker-samba?icon=github&label=forks)
![Github issues](https://img.shields.io/github/issues/KruseCarsten/docker-samba)
![Github last-commit](https://img.shields.io/github/last-commit/KruseCarsten/docker-samba)

Lightweight, multi-architecture Docker container for providing SMB/CIFS network shares using Samba.

> **Disclaimer:** This is an unofficial community image and is not affiliated with or endorsed by the official Samba team.

## Features
* Easy configuration of users, workgroup, and shares via environment variables or a custom `smb.conf`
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
      - "137:137/udp"
      - "138:138/udp"
      - "139:139"
      - "445:445"
    environment:
      - SAMBA_USER=smbuser
      - SAMBA_PASS=secretpassword
      - SAMBA_SHARE=data
      - SAMBA_WORKGROUP=WORKGROUP
      - SAMBA_UID=1000
      - SAMBA_GID=1000
    volumes:
      - ./data:/mnt
```

### Using `docker run`
```bash
docker run -d \
  --name samba \
  -p 137:137/udp \
  -p 138:138/udp \
  -p 139:139 \
  -p 445:445 \
  -e SAMBA_USER=smbuser \
  -e SAMBA_PASS=secretpassword \
  -e SAMBA_SHARE=data \
  -v /path/to/data:/mnt \
  bksolutions/samba:latest
```

## Configuration

### Environment Variables

| Variable | Default | Description |
| :--- | :--- | :--- |
| `SAMBA_USER` | `smbuser` | Username for SMB authentication |
| `SAMBA_PASS` | – | Password for the SMB user |
| `SAMBA_SHARE` | `share` | Name of the network share |
| `SAMBA_WORKGROUP` | `WORKGROUP` | Windows/SMB workgroup name |
| `SAMBA_UID` | `1000` | User ID for host file permissions |
| `SAMBA_GID` | `1000` | Group ID for host file permissions |

### Custom `smb.conf`
If you mount your own configuration file to `/etc/samba/smb.conf`, the container will use it instead of generating a default configuration:

```yaml
volumes:
  - ./data:/mnt
  - ./smb.conf:/etc/samba/smb.conf:ro
```

## License & Legal
* The files in this repository (Dockerfile, entrypoint scripts, documentation) are licensed under the **MIT License** – see the [LICENSE](LICENSE) file for details.
* **Samba** itself is free software distributed under the **GNU General Public License v3 (GPLv3)**.
