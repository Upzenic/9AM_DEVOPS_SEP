Docker Task-2: Display Container Details on a Web Page
Practice environment: Killercoda Ubuntu
1. Objective
Create a Docker image that starts an Nginx web server and displays the container name, container IP address, and current date/time on a web page. The page is generated when the container starts, so the IP and date are not hard-coded.
2. Lab architecture and files
The lab uses the following components:
•	Practice environment: Killercoda Ubuntu.
•	Docker base image: nginx:latest.
•	Custom image name and tag: container-details:v1.
•	Container name and hostname: task2-nginx.
•	Port mapping: host port 8081 to container port 80.
•	Files to create: Dockerfile and entrypoint.sh.
3. Create the Task-2 directory
Move to the Docker folder in the repository and create a separate directory for Task-2:
cd ~/9AM_DEVOPS_SEP/docker/
mkdir Task-2
cd Task-2/
pwd
Expected project structure:
9AM_DEVOPS_SEP/
└── docker/
    ├── Task-1/
    └── Task-2/
        ├── Dockerfile
        └── entrypoint.sh
4. Create entrypoint.sh
Create the shell script. It reads the container hostname, obtains the container IP, reads the current date/time, writes those values into an HTML page, and then starts Nginx.
vim entrypoint.sh
#!/bin/sh

CONTAINER_NAME="${CONTAINER_NAME:-$(hostname)}"
CONTAINER_IP=$(hostname -i | awk '{print $1}')
CURRENT_DATE=$(date)

cat > /usr/share/nginx/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Docker Container Details</title>
</head>
<body>
    <h1>Docker Container Details</h1>
    <p>Container Name: $CONTAINER_NAME</p>
    <p>Container IP: $CONTAINER_IP</p>
    <p>Date: $CURRENT_DATE</p>
</body>
</html>
EOF

echo "Starting Nginx web server..."

exec nginx -g 'daemon off;'
Vim save instructions: press i to enter Insert mode, paste the script, press Esc, type :wq, and press Enter.
5. Understand entrypoint.sh
Command / variable	Purpose
hostname	Returns the container hostname.
hostname -i	Returns the IP address(es) associated with the container.
awk '{print $1}'	Selects the first IP address from the command output.
date	Returns the current date and time.
cat > .../index.html	Writes the generated HTML page to Nginx's web root.
CONTAINER_NAME	Uses the value passed at container startup; falls back to hostname.
exec nginx -g 'daemon off;'	Starts Nginx in the foreground so it remains the main container process.
6. Create the Dockerfile
Create the Dockerfile in the same Task-2 directory:
vim Dockerfile
FROM nginx:latest

COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

EXPOSE 80

CMD ["/entrypoint.sh"]
Save in Vim with Esc, :wq, and Enter.
7. Understand the Dockerfile instructions
Instruction	Explanation
FROM nginx:latest	Uses the official Nginx image as the base image.
COPY entrypoint.sh /entrypoint.sh	Copies the startup script into the image.
RUN chmod +x /entrypoint.sh	Makes the script executable during image build.
EXPOSE 80	Documents that the containerized web server uses port 80; it does not publish the port by itself.
CMD ["/entrypoint.sh"]	Runs the script when a container is started from this image.
8. Check the files
ls -l
cat Dockerfile
cat entrypoint.sh
9. Build the custom Docker image
Run the build command from inside the Task-2 directory:
docker image build -t container-details:v1 .
docker image ls
Command breakdown: docker image build builds an image; -t assigns the name and tag container-details:v1; the final dot (.) sets the current directory as the build context.
10. Run the container
Start the container with a name, hostname, environment variable, and published port:
docker run -d --name task2-nginx --hostname task2-nginx -e CONTAINER_NAME=task2-nginx -p 8081:80 container-details:v1
Option	Meaning
-d	Runs the container in detached/background mode.
--name task2-nginx	Assigns the Docker container name.
--hostname task2-nginx	Sets the hostname visible from inside the container.
-e CONTAINER_NAME=task2-nginx	Passes an environment variable into the container.
-p 8081:80	Maps host port 8081 to container port 80.
container-details:v1	Specifies the image used to create the container.
11. Verify and test
Check that the container is running:
docker ps
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' task2-nginx
docker logs task2-nginx
curl http://localhost:8081
The inspect command prints the container IP address. The curl command requests the web page through host port 8081. If the lab provides a browser/port preview feature, open the forwarded port 8081 there as well.
12. Example web page output
The values below are illustrative. Your actual container IP and date/time will vary.
Docker Container Details
Container Name: task2-nginx
Container IP: 172.17.0.3 (example only)
Date: the current date and time when the container starts
13. Troubleshooting
•	Container exits immediately: run docker ps -a and docker logs task2-nginx to inspect the failure.
•	Container name already exists: remove the old container with docker rm -f task2-nginx, then run the docker run command again.
•	Port 8081 is already in use: choose another free host port, for example -p 8082:80, and curl that host port.
•	curl cannot connect: verify the container is running with docker ps and check the published port mapping.
•	The displayed IP differs from 172.17.0.3: this is normal. Docker assigns IP addresses dynamically; use the IP reported by docker inspect.
14. Key concepts learned
•	A Docker image is a template; a container is a running instance created from an image.
•	The base image is nginx:latest. The custom image is container-details:v1.
•	A startup script can collect runtime information and generate a web page when the container starts.
•	Environment variables pass configuration into a container.
•	The container's private IP is different from the host port used to reach the application.
•	EXPOSE documents the container port; -p publishes a host-to-container port mapping.
15. Practical completion checklist
☐ Created the Task-2 directory
☐ Created entrypoint.sh
☐ Created Dockerfile
☐ Built container-details:v1
☐ Started task2-nginx
☐ Verified the container using docker ps
☐ Checked the container IP using docker inspect
☐ Tested the page using curl

