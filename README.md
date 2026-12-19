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