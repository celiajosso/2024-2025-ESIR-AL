# ESIR-as-a-Service by Tom CHAUVEL and Célia JOSSO

## Date of return : 17 November 2024

Please find the full report [here](/report/report.pdf)

## Introduction

Our ESIR-as-a-Service project aims to provide a platform for academic and administrative services within the ESIR school in Rennes, France. By streamlining operations, the project facilitates easy interaction among students, teachers, and administrative staff across multiple services. The primary goals of this project are reliability, maintainability and security.

The repository for this project is hosted on [GitLab](https://gitlab.istic.univ-rennes1.fr/cejosso/esir-as-a-service-2024).

---

## Selected Services

The following table summarizes the chosen services and the reason for their selection:

| **Feature**              | **Chosen Service**                               | **Reason**                                                                                     |
|--------------------------|-------------------------------------------------|---------------------------------------------------------------------------------------------------|
| Note-Taking             | [Memos](https://www.usememos.com/)              | Lightweight, Markdown-based note-taking interface.                                               |
| File Synchronization    | [OwnCloud](https://owncloud.com/)               | Secure file synchronization, lightweight setup, self-hosted for privacy.                         |
| Source Code Management  | [Gitea](https://about.gitea.com/)               | Lightweight, Git-based version control, open-source and easy to set up.                          |
| Instant Messaging/Chat  | [Mattermost](https://mattermost.com/)           | Scalable, secure chat solution with compatibility on ARM-based devices.                          |
| Content Management      | [Hugo](https://gohugo.io/)                      | Fast static site generation, supports Markdown for simple blog or site creation.                 |
| Photo Management        | [OwnCloud](https://owncloud.com/)               | Integrated with file synchronization, simplifying deployment.                                    |
| Password Manager        | [Vaultwarden](https://www.vaultwarden.net/)     | Lightweight, self-hosted fork of Bitwarden for secure password storage and sharing.              |

---

## Deployment

### Prerequisites
- **Docker**: Install using the `docker_install.bash` script provided.
- **Virtual Machines**: Created via the ISTIC platform. Details of the VMs are as follows:

| **VM Name**            | **Password**       | **IP Address**      |
|------------------------|--------------------|---------------------|
| `al-josso-chauvel-1`  | `password-vm-1`   | `148.60.11.59`      |
| `al-josso-chauvel-2`  | `password-vm-2`   | `148.60.11.37`      |
| `al-josso-chauvel-3`  | `password-vm-3`   | `148.60.11.76`      |

### Docker Swarm Setup
- **Initialize Swarm**: Run `docker swarm init` on `VM1`.
- **Join Workers**: Add `VM2` and `VM3` using the token provided during initialization.

### SSL Configuration
SSL certificates were set up using `acmesh.sh` for securing all services. Certificates are managed via Docker for easy updates.

---

## Service Configuration

### Domain Names
Subdomains were created under `aquabx.ovh` for each service (e.g. `https://owncloud.esir.aquabx.ovh`, `https://gitea.esir.aquabx.ovh`).

### Keycloak Integration
Keycloak is used to centralize authentication for services like Gitea and Memos. Detailed setup instructions and a demo video (`demo_config_keycloak.mp4`) are included in the repository.

### Persistent Storage and Dependencies
Each service is configured with persistent storage and database dependencies.

| **Service**            | **Database**               | **Persistent Storage**              | **Dependencies**          |
|------------------------|---------------------------|-------------------------------------|---------------------------|
| Vaultwarden            | PostgreSQL: `db-vaultwarden` | `vaultwarden-volume`               | `db-vaultwarden`          |
| OwnCloud               | PostgreSQL: `db-owncloud` | `owncloud-volume`                  | N/A                      |
| Memos                  | PostgreSQL: `db-memos`    | `memos-volume`   | N/A    |
| Mattermost                  | PostgreSQL: `db-mattermost`    | `mattermost-volume`   | N/A    |
| Gitea                  | PostgreSQL: `db-gitea`    | `gitea1-volume`, `gitea2-volume`   | Exposed on port `2222`    |

---

## Service Status

| **Service**   | **Deployed** | **Configured** | **Password Changed** | **Functional** | **Extra: SSO** |
|---------------|--------------|----------------|-----------------------|----------------|----------------|
| Memos         | Yes          | Yes            | Yes                  | Yes            | Yes            |
| OwnCloud      | Yes          | Yes            | Yes                  | Yes            | No             |
| Gitea         | Yes          | Yes            | Yes                  | Yes            | Yes            |
| Mattermost    | Yes          | Yes            | Yes                  | Yes            | No             |
| Hugo          | Yes          | Yes            | Yes                  | Yes            | No             |
| Vaultwarden   | Yes          | Yes            | Yes                  | Yes            | No             |

---

## Security and Environment Variables

To enhance security:
- Credentials are stored in `.env` files to avoid exposure in source code.
- Deployment uses a single command:
```bash
source .env && docker stack deploy -c <(docker compose config | (sed "/published:/s/\"//g") | (sed "/^name:/d")) stackdemo
