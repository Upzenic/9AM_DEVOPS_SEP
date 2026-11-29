Task-1: Create Nginx Image with Custom Web Page
Objective
Create a Docker image using Nginx that displays a custom web page when accessed through a browser.
Directory Creation
mkdir Task-1
cd Task-1
pwd
Create Custom Web Page
Create index.html
vim index.html
Content of index.html
<h1>Hello Bhavya for Working on Task1</h1>
Verify File
cat index.html
Create Dockerfile
vim Dockerfile
Content of Dockerfile
FROM nginx:latest

COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
Verify Dockerfile
cat Dockerfile
Build Docker Image
docker build -t ngnix-task1:v1 .
Verify Image
docker image ls
Run Container
docker run -d --name task1-nginx -p 8080:80 ngnix-task1:v1
Verify Running Container
docker ps
or
docker ps -a
Verify Host IP
hostname -I
Access Application
curl 172.30.1.2:8080
Verify Content Inside Container
docker exec -it task1-nginx bash
Check Web Root Directory
ls -l /usr/share/nginx/html
Verify Custom Web Page
cat /usr/share/nginx/html/index.html
Output
<h1>Hello Bhavya for Working on Task1</h1>
Browser Verification
Open Killercoda Traffic Port Access and access:
Port 8080
Expected Output
Hello Bhavya for Working on Task1
Docker Concepts Used
•	Docker Image
•	Docker Container
•	Dockerfile
•	Nginx Web Server
•	Port Mapping (8080:80)
•	COPY Instruction
•	EXPOSE Instruction
GitHub Structure
bhavya/
└── docker/
    └── Task-1/
        ├── Dockerfile
        ├── index.html
        └── README.md
Git Commands
git add .
git commit -m "Added Docker Task-1 Nginx custom web page"
git push origin bhavya
Challenges Faced
Issue
While accessing the custom web page, Nginx returned:
403 Forbidden
Cause
The index.html file had restrictive permissions:
-rw-------
Only the root user could read the file, while the Nginx process could not access it.
Resolution
chmod 644 /usr/share/nginx/html/index.html
Verification
curl localhost:8080
Result
Nginx was able to read the file successfully and display the custom web page in the browser.
Conclusion
Successfully created a custom Nginx Docker image, deployed a container using port mapping, verified the application through terminal and browser, and resolved a file permission issue that caused a 403 Forbidden error.

