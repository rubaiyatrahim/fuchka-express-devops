# Fuchka Express — Eid Launch DevOps & Chaos Engineering

End-to-end CI/CD, multi-OS automation, Infrastructure-as-Code, observability, and incident response platform for **Fuchka Express (Dhaka)**.

* **DevOps Engineer:** Md. Rubaiyat Rahim (`<your-github-username>`)
* **Signature Flavor:** `Rubaiyat's Naga Tetul Blast 🌶️`

---

## Mission Verification Gallery

### Mission 1: Hire the Butler
Jenkins controller runs as a `systemd` service on `butler` (`ostadvm`) with admin user `<your-github-username>-admin`, system message `Fuchka Express CI: run by Md. Rubaiyat Rahim`, and both `shop` (`linux`, SSH) and `accounts-pc` (`windows`, inbound agent) connected and online. Jenkins is also installed on Windows via the MSI installer.

![S1](screenshots/S1-butler.png)
---

### Mission 2: Morning Report
Scheduled daily via `cron('H 8 * * *')` on the `shop` (`linux`) agent. Collects hostname, uptime, CPU load, memory (`free -m`), disk (`df -h`), top 5 processes by CPU, `docker ps`, and open ports (`ss -tulpn`), grades each metric `A`–`F`, publishes the styled HTML report card via the HTML Publisher plugin, archives `report.html`, and marks the build `UNSTABLE` if any metric gets an `F`.

![S2](screenshots/S2-report-card.png)
---

### Mission 3: Two Kitchens
Parameterized cross-OS pipeline (`TARGET = both | linux | windows`) running `scripts/linux/kitchen_clean.sh` on `shop` (`linux`) and `scripts/windows/kitchen_clean.ps1` on `accounts-pc` (`windows`) in parallel. Performs `/tmp` cleanup and log rotation on Linux alongside disk usage, top 10 running services reporting, and temp cleanup on Windows, with failure alerts identifying which kitchen failed.

![S3](screenshots/S3-two-kitchens.png)
---

### Mission 4: Open the Shop (CI/CD & Automated Rollback)
GitHub webhook-driven pipeline (`app/Jenkinsfile`) running tests, building commit-SHA Docker images, pushing to Docker Hub, deploying to `/opt/fuchka-express` over SSH, and verifying `/api/health` against PostgreSQL.

![S4](screenshots/S4-shop-open.png)

**Automated Rollback on Failed Health Check:**
Pushed a broken commit causing `/api/health` to return HTTP 500; the pipeline detected the failure and automatically rolled back to the previous healthy image tag.

![S5](screenshots/S5-rollback.png)
---

### Mission 5: Eid Rush (Infrastructure as Code with Terraform on AWS)
Automated AWS provisioning and teardown pipelines managed via Terraform with remote state stored in S3 (`rubaiyatrahim-fuchka-tfstate`, region `ap-southeast-1`) and state locking via DynamoDB (`fuchka-tfstate-lock`). All AWS credentials are injected securely from Jenkins Credentials.

* **Provisioning Pipeline (`jenkins/Jenkinsfile.eid-rush`):** Runs `terraform fmt -check` → `validate` → `plan -out=tfplan` → manual approval gate (`"Boss, approve the Eid server?"`) → `apply`.
* **AWS Resources (`terraform/`):**
  * Public subnet, Internet Gateway, and route table inside the default VPC.
  * Security Group (`fuchka-eid-rush-sg`) allowing SSH (`22`), HTTP (`80`), and Zabbix Agent (`10050`).
  * Free-tier EC2 instance (`t3.micro`, Ubuntu 24.04 LTS) tagged `Owner=rubaiyatrahim`.
  * Automated `user_data` script installing and configuring **Zabbix Agent 2** for active auto-registration (`HostMetadata=eid-rush-ec2`).
* **Destroy Pipeline (`jenkins/Jenkinsfile.eid-over`):** Safely runs `terraform destroy` only when the user explicitly types `destroy` into the `CONFIRM` parameter.

![S6 - Eid Rush Terraform Pipeline](screenshots/S6-eid-rush.png)