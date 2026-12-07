DOCKER TASK 4
Create a Docker Image with SSH Access
Ubuntu 22.04  |  OpenSSH Server  |  Port Mapping
1. Objective
Create a custom Docker image based on Ubuntu 22.04, install and configure OpenSSH Server, enable root login and password authentication for this lab, and run a container that can be accessed through SSH from the host machine.
•	Write a Dockerfile to install and configure OpenSSH Server.
•	Build a custom Docker image.
•	Create and run a container from that image.
•	Publish container port 22 on host port 2222.
•	Connect to the container using an SSH client.
•	Verify the SSH process, configuration, logs, and port mapping.
2. Prerequisites
•	A Linux environment such as KillerCoda Ubuntu, an Ubuntu VM, or a Linux host with Docker installed.
•	Docker Engine running and permission to execute Docker commands.
•	A terminal with an SSH client. Check with: ssh -V
•	Basic Linux commands such as mkdir, cd, nano, cat, and ls.
Check Docker before starting:
docker --version
docker ps
If Docker reports a permission error, use an account/environment with Docker access. On a Linux VM where Docker requires elevated privileges, prefix Docker commands with sudo.
3. Understand What You Are Building
The Docker image is the template. The container is the running instance created from that image. OpenSSH Server runs inside the container and listens on container port 22.
Component	Meaning in this practical
Base image	ubuntu:22.04 – the operating system layer.
Docker image	ssh-image – our custom image containing Ubuntu and OpenSSH Server.
Container	ssh-container – the running instance of ssh-image.
Container port	22 – the port on which the SSH server listens inside the container.
Host port	2222 – the port used from the host to reach the container.

Connection flow:
SSH client on host
      |
      |  localhost:2222
      v
Docker port mapping: host 2222  --->  container 22
                                      |
                                      v
                               OpenSSH Server (sshd)
4. Step 1 – Create the Working Directory
Create a separate folder for this practical and move into it:
mkdir Task-4
cd Task-4
Verify the current location and list its contents:
pwd
ls -la
Expected result: the current path ends in Task-4. The directory should be empty before you create the Dockerfile.
5. Step 2 – Create the Dockerfile
A Dockerfile is a text file containing instructions used by Docker to build an image. The filename must be exactly Dockerfile, with no file extension.
nano Dockerfile
Paste the following Dockerfile:
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y openssh-server

RUN mkdir -p /var/run/sshd

RUN echo 'root:root123' | chpasswd

RUN sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config

RUN sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

RUN sed -i 's/session\s*required\s*pam_loginuid.so/session optional pam_loginuid.so/' /etc/pam.d/sshd

RUN ssh-keygen -A

EXPOSE 22

CMD ["/usr/sbin/sshd", "-D"]
Save in nano: press CTRL+O, press Enter to confirm the filename, then press CTRL+X to exit.
Confirm that the file exists and review its contents:
ls -l
cat Dockerfile
6. Dockerfile – Explanation of Each Instruction
Instruction	Explanation
FROM ubuntu:22.04	Selects Ubuntu 22.04 as the base image.
ENV DEBIAN_FRONTEND=noninteractive	Prevents package installation from asking interactive configuration questions during the build.
RUN apt-get update && apt-get install -y openssh-server	Updates Ubuntu package information and installs OpenSSH Server. && runs the install only if the update succeeds.
RUN mkdir -p /var/run/sshd	Creates the runtime directory used by the SSH daemon. -p avoids an error if it already exists.
RUN echo 'root:root123' | chpasswd	Sets the root account password to root123 for this disposable lab.
PermitRootLogin yes	Allows the root account to authenticate through SSH.
PasswordAuthentication yes	Enables password-based SSH authentication.
PAM sed command	Makes pam_loginuid.so optional for the SSH session; this can avoid a loginuid-related PAM issue in some containers.
RUN ssh-keygen -A	Generates missing SSH host keys. The server needs host keys to identify itself to SSH clients.
EXPOSE 22	Documents that the application listens on container port 22. It does not publish the port on the host by itself.
CMD ["/usr/sbin/sshd", "-D"]	Starts sshd in the foreground. -D keeps it as the container's main running process.

7. Step 3 – Build the Docker Image
Run this command from inside Task-4, where the Dockerfile is saved:
docker build -t ssh-image .
Command part	Meaning
docker build	Builds an image using instructions in a Dockerfile.
-t ssh-image	Assigns the image the name ssh-image. Docker uses the latest tag by default when no tag is supplied.
.	Uses the current directory as the build context and looks for a file named Dockerfile there.

Wait for the build to finish. Then list the images:
docker images
Expected result: a row for repository ssh-image with tag latest. The image ID and size will differ on your system.
REPOSITORY   TAG       IMAGE ID       CREATED          SIZE
ssh-image    latest    <image-id>     <time>           <size>
Important: building an image does not automatically start a container. The image is the template; the next step creates and starts a container from it.
8. Step 4 – Run the Container
Create and start a container from the custom image:
docker run -d --name ssh-container -p 2222:22 ssh-image
Command part	Explanation
docker run	Creates and starts a new container.
-d	Runs the container in detached mode (in the background).
--name ssh-container	Gives the container the name ssh-container.
-p 2222:22	Maps host port 2222 to container port 22. Format: HOST_PORT:CONTAINER_PORT.
ssh-image	The image from which the container is created.

Check that the container is running:
docker ps
Expected result: ssh-container should appear with a status similar to Up. The ID will differ.
CONTAINER ID   IMAGE       COMMAND                  STATUS
<container-id> ssh-image   "/usr/sbin/sshd -D"      Up ...
Verify the published port:
docker port ssh-container
Expected output will be similar to:
22/tcp -> 0.0.0.0:2222
Depending on the environment, Docker may display 127.0.0.1:2222 or an IPv6 mapping as well. The important point is that host port 2222 forwards to container port 22.
9. Step 5 – Test the SSH Connection
From the host terminal, connect to the SSH server inside the container:
ssh root@localhost -p 2222
Part	Meaning
ssh	Starts the SSH client.
root	The username configured inside the container.
localhost	Connects to the host machine where Docker published the port.
-p 2222	Uses host port 2222 instead of the SSH default port 22.

On the first connection, SSH may ask whether you trust the server's host key. Type yes and press Enter. Then enter the lab password:
Password: root123
The password will not appear on the screen as you type. This is normal terminal behaviour.
If the connection succeeds, the prompt will change to a root shell inside the container, similar to:
root@<container-id>:/#
Run these commands while connected through SSH:
whoami
hostname
cat /etc/os-release
•	whoami should display root.
•	hostname should display the container hostname or container ID, depending on the environment.
•	cat /etc/os-release should show Ubuntu 22.04 information.
Exit the SSH session and return to the host terminal:
exit
10. Step 6 – Verification Commands
Run these commands from the host terminal.
A. Check the running container
docker ps
Confirms that ssh-container is running.
B. Check port mapping
docker port ssh-container
Confirms that container port 22 is published on host port 2222.
C. Check the SSH daemon process
docker exec -it ssh-container ps -ef | grep '[s]shd'
docker exec runs a command inside a running container. ps -ef lists processes; grep filters for sshd.
D. Check SSH configuration
docker exec ssh-container grep -E '^(PermitRootLogin|PasswordAuthentication)' /etc/ssh/sshd_config
Both settings should show yes.
E. Check SSH host keys
docker exec ssh-container ls -l /etc/ssh/ssh_host_*
Verifies that SSH host key files were generated.
F. View container logs
docker logs ssh-container
Displays the container's standard output and error logs. sshd may produce little output during normal operation.
Expected configuration output:
PermitRootLogin yes
PasswordAuthentication yes
11. Troubleshooting Common Errors
Problem 1: Connection refused
ssh: connect to host localhost port 2222: Connection refused
Possible causes: the container is stopped, sshd did not start, or port mapping is missing/incorrect. Check:
docker ps -a
docker logs ssh-container
docker port ssh-container
docker exec ssh-container ps -ef | grep '[s]shd'
Problem 2: Permission denied
Permission denied (publickey,password).
Check the SSH settings:
docker exec ssh-container grep -E '^(PermitRootLogin|PasswordAuthentication)' /etc/ssh/sshd_config
Both settings should show yes. Confirm that you are using username root and the lab password. If you changed the Dockerfile, rebuild the image and recreate the container.
Problem 3: Container exits immediately
docker ps -a
docker logs ssh-container
Confirm that the Dockerfile contains CMD ["/usr/sbin/sshd", "-D"]. The -D option keeps sshd in the foreground so it remains the main container process.
Problem 4: Container name is already in use
If ssh-container already exists, Docker will not create another container with the same name. For this disposable lab, remove the old container:
docker ps -a
docker rm -f ssh-container
Then run the docker run command again.
Problem 5: Port is already allocated
Another process or container may already use host port 2222. Check running containers with docker ps. Stop/remove the conflicting lab container, or use another unused host port, for example:
docker run -d --name ssh-container -p 2223:22 ssh-image
If you use host port 2223, connect with ssh root@localhost -p 2223.
12. Complete Practical Workflow
Use this as a quick run-through after understanding the explanations above:
mkdir Task-4
cd Task-4
nano Dockerfile
# Paste the Dockerfile from Step 2, save and exit
cat Dockerfile
docker build -t ssh-image .
docker images
docker run -d --name ssh-container -p 2222:22 ssh-image
docker ps
docker port ssh-container
ssh root@localhost -p 2222
# Enter password: root123
whoami
hostname
cat /etc/os-release
exit
docker exec -it ssh-container ps -ef | grep '[s]shd'
docker logs ssh-container
13. Cleanup – Remove the Lab Resources
After completing the practical, stop and remove the container:
docker stop ssh-container
docker rm ssh-container
Remove the custom image if you no longer need it:
docker rmi ssh-image
Verify cleanup:
docker ps -a
docker images
14. Important Commands to Remember
Command / setting	Purpose
FROM	Chooses the base image.
RUN	Executes commands while the image is being built.
ENV	Sets an environment variable in the image.
EXPOSE 22	Documents the container port; does not publish it to the host.
CMD	Defines the default command when a container starts.
sshd	The SSH server daemon.
-D	Keeps sshd in the foreground.
-p 2222:22	Publishes host port 2222 to container port 22.
docker exec	Runs a command inside an existing running container.
docker logs	Displays the container's standard output and error logs.

15. Expected Result
A custom Docker image named ssh-image is successfully built from Ubuntu 22.04. A container named ssh-container runs from this image with OpenSSH Server listening on port 22. Host port 2222 is mapped to container port 22, and an SSH client can connect to the container using the root account and the lab password.
16. Final Requirements Validation
Requirement	How to verify	Expected result
OpenSSH Server installed	Dockerfile / process check	sshd process is running.
Root login enabled	Inspect sshd_config	PermitRootLogin yes
Password authentication enabled	Inspect sshd_config	PasswordAuthentication yes
Root password configured	SSH login test	Lab password authenticates.
Container port 22 exposed	Inspect Dockerfile	EXPOSE 22
Host port mapped	docker port ssh-container	Host 2222 maps to container 22.
SSH access works	ssh root@localhost -p 2222	A root shell opens inside the container.

17. Security Note
This practical deliberately enables root login and uses a simple password so you can learn SSH configuration. Use it only in an isolated training environment. Do not use the password root123, root password authentication, or publicly exposed SSH access in production. For real deployments, use a non-root account, strong authentication such as SSH keys, restricted network access, and proper secret management.
Conclusion
In this practical, we created a custom Docker image using Ubuntu 22.04, installed and configured OpenSSH Server, enabled root login and password authentication for the lab, and started the SSH daemon in the foreground. We then created a container, mapped host port 2222 to container port 22, tested remote access using SSH, and verified the configuration.

