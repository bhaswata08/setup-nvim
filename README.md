# AUTO SETUP NVIM and Mason

Mason was giving me headaches due to basic tools like pip, go, rust and npm not being available on remote servers in my work.

Didnt have sudo perms so made a script which auto installs all the essential requirements for me without sudo.

to execute, set perms of all scripts to executible

```sh
chmod +x setup.sh
chmod +x common.sh
chmod +x modules/*.sh

./setup.sh
```
