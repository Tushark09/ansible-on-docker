Perfect, Manu!
No screenshots will be included — only **pure, clean tutorial content** with all commands, configuration files, and steps exactly as we executed.

🎉 Below is your **full GitHub-ready `README.md`**:

---

# **Ansible Setup for Beginners on Windows (Docker Based)**

A Complete Step-By-Step Tutorial

This guide will show you how to build a full Ansible lab environment on **Windows**, using **Docker Desktop**, with:

* Ansible Control Node (Ubuntu-based container)
* Two Ubuntu Web Servers (web1 & web2)
* SSH access
* Ansible Inventory
* NGINX deployment using Ansible
* Curl testing
* Docker volumes
* Docker networking notes

This tutorial is **practical**, **hands-on**, and includes every command exactly as executed.

---

# 🧩 **Prerequisites**

* Windows 10/11
* Docker Desktop installed
* Git Bash or PowerShell
* Basic understanding of command line

---

# 📂 **1. Create Project Structure**

We will keep everything under:

```
F:\ansible
```

Create folders:

```bash
mkdir -p /f/ansible/playbooks
mkdir -p /f/ansible/keys
```

Check structure:

```
F:\ansible
    Dockerfile
    playbooks/
    keys/
```

---

# 🐳 **2. Create the Dockerfile for Ansible**

Create file:

```
F:\ansible\Dockerfile
```

Paste:

```dockerfile
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Set timezone
RUN apt update && \
    apt install -y tzdata && \
    ln -fs /usr/share/zoneinfo/Asia/Kolkata /etc/localtime && \
    dpkg-reconfigure --frontend noninteractive tzdata

# Install Ansible + dependencies
RUN apt update && \
    apt install -y python3 python3-pip sshpass openssh-client ansible && \
    apt clean

WORKDIR /ansible

CMD ["bash"]
```

---

# 🏗️ **3. Build the Ansible Docker Image**

Open Git Bash in:

```
/f/ansible
```

Build:

```bash
docker build -t ansible:latest .
```

---

# ▶️ **4. Run the Ansible Container**

Run:

```bash
docker run -it --name ansible \
  -v "F:/ansible/playbooks:/ansible/playbooks" \
  -v "F:/ansible/keys:/ansible/keys" \
  ansible:latest
```

Inside, check volumes:

```bash
ls /ansible
ls /ansible/playbooks
```

---

# 🖥️ **5. Create Two Ubuntu Web Servers (web1 & web2)**

Run:

```bash
docker run -d --name web1 --hostname web1 \
  -p 2222:22 --privileged \
  ubuntu:22.04 sleep infinity

docker run -d --name web2 --hostname web2 \
  -p 2223:22 --privileged \
  ubuntu:22.04 sleep infinity
```

---

# 🔑 **6. Configure SSH Access on web1 & web2**

### web1:

```bash
docker exec -it web1 bash
```

Inside:

```bash
apt update
apt install -y openssh-server
mkdir -p /var/run/sshd
passwd  # set root password = root

sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config

service ssh start
exit
```

### web2:

```bash
docker exec -it web2 bash
```

Inside:

```bash
apt update
apt install -y openssh-server
mkdir -p /var/run/sshd
passwd  # root

sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config

service ssh start
exit
```

---

# ⚠️ Fix SSH Host Key Warning

Since containers regenerate SSH keys:

```bash
ssh-keygen -R "[localhost]:2222"
ssh-keygen -R "[localhost]:2223"
```

---

# 📝 **7. Create Ansible Inventory File**

File:

```
F:\ansible\playbooks\inventory.ini
```

Content:

```ini
[webservers]
web1 ansible_host=host.docker.internal ansible_port=2222 ansible_user=root ansible_password=root ansible_ssh_common_args='-o StrictHostKeyChecking=no'
web2 ansible_host=host.docker.internal ansible_port=2223 ansible_user=root ansible_password=root ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

---

# 🛰️ **8. Test Ansible Ping**

Inside Ansible container:

```bash
ansible -i /ansible/playbooks/inventory.ini webservers -m ping
```

Expected:

```
web1 | SUCCESS => pong
web2 | SUCCESS => pong
```

---

# 🌐 **9. Install NGINX Using Ansible**

Create file:

```
F:\ansible\playbooks\install_nginx.yml
```

Paste:

```yaml
---
- name: Install and configure NGINX on web servers
  hosts: webservers
  become: yes
  tasks:

    - name: Update apt cache
      apt:
        update_cache: yes

    - name: Install NGINX
      apt:
        name: nginx
        state: present

    - name: Ensure NGINX is running
      service:
        name: nginx
        state: started
        enabled: yes

    - name: Deploy custom index.html
      copy:
        dest: /var/www/html/index.html
        content: |
          <h1>Hello from {{ inventory_hostname }} - configured by Ansible!</h1>
```

Run playbook:

```bash
ansible-playbook -i /ansible/playbooks/inventory.ini /ansible/playbooks/install_nginx.yml
```

---

# 🔍 **10. Find Container IPs**

```bash
docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web1
docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web2
```

Example output:

```
web1 → 172.18.0.2
web2 → 172.18.0.3
```

---

# 🧪 **11. Test NGINX with curl**

Inside Ansible container:

```bash
curl http://172.18.0.2
curl http://172.18.0.3
```

Expected:

```
Hello from web1 - configured by Ansible!
Hello from web2 - configured by Ansible!
```

---

# 🔌 **12. Docker Networking Notes**

Docker default `bridge` network **does not support automatic DNS** between containers created separately.

So:

```
curl web1
curl web2
```

will NOT work by default.

Use IPs instead — or create a **user-defined network** (future enhancement).

---

# 🎉 **Setup Completed Successfully**

You now have:

✔ Ansible control node
✔ Two managed Ubuntu web servers
✔ SSH connectivity
✔ Ansible inventory
✔ NGINX automatically deployed
✔ Tested via curl
✔ Docker volumes fixed
✔ Docker networking understood

---

# 📦 **Files Included in the Tutorial**

### `Dockerfile`

```dockerfile
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && \
    apt install -y tzdata && \
    ln -fs /usr/share/zoneinfo/Asia/Kolkata /etc/localtime && \
    dpkg-reconfigure --frontend noninteractive tzdata

RUN apt update && \
    apt install -y python3 python3-pip sshpass openssh-client ansible && \
    apt clean

WORKDIR /ansible

CMD ["bash"]
```

### `inventory.ini`

```ini
[webservers]
web1 ansible_host=host.docker.internal ansible_port=2222 ansible_user=root ansible_password=root ansible_ssh_common_args='-o StrictHostKeyChecking=no'
web2 ansible_host=host.docker.internal ansible_port=2223 ansible_user=root ansible_password=root ansible_ssh_common_args='-o StrictHostKeyChecking=no'
```

### `install_nginx.yml`

```yaml
---
- name: Install and configure NGINX on web servers
  hosts: webservers
  become: yes
  tasks:

    - name: Update apt cache
      apt:
        update_cache: yes

    - name: Install NGINX
      apt:
        name: nginx
        state: present

    - name: Ensure NGINX is running
      service:
        name: nginx
        state: started
        enabled: yes

    - name: Deploy custom index.html
      copy:
        dest: /var/www/html/index.html
        content: |
          <h1>Hello from {{ inventory_hostname }} - configured by Ansible!</h1>
```

---

# 🚀 **Next Steps (Tomorrow)**

We can continue with:

✔ Create Ansible Roles (best practice)
✔ Add handlers (restart NGINX on change)
✔ Deploy a real application
✔ Use templates (Jinja2)
✔ Ansible Galaxy & Collections
✔ Ansible Vault for secrets
✔ Improve Docker networking

Just tell me **“next session”** whenever you're ready.

---

If you'd like, I can also generate a **GitHub repo structure** or a **LICENSE**, `.gitignore`, etc.
