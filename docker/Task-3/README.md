TASK 3
Shell Script to Create 10 Docker Containers
Automatically check, remove, and recreate containers with the same names
1. Objective
Create a shell script that automatically creates 10 Docker containers. Before creating each one, the script checks whether a container with the same name already exists. If found, it stops and removes that container, then creates a fresh container using the same name.
2. Prerequisites
•	Ubuntu/Linux system
•	Docker Engine installed
•	Basic Linux command knowledge
Verify Docker installation:
docker --version
Expected output (version/build values vary):
Docker version xx.x.x, build xxxxx
Check whether the Docker service is running:
sudo systemctl status docker
If Docker commands require elevated permissions in your lab, prefix them with sudo (for example, sudo docker ps).
3. Step 1 – Create the Project Directory
Create a directory for Task-3 and move into it:
mkdir -p ~/Task-3
cd ~/Task-3
Verify the current directory:
pwd
Expected output:
/home/ubuntu/Task-3
4. Step 2 – Create the Shell Script
Open a new script file:
vi create_10_containers.sh
Press i to enter Insert Mode, then paste this script:
#!/bin/bash

IMAGE="nginx"

for i in {1..10}
do
    CONTAINER_NAME="container$i"

    # Check whether a container with this name already exists
    if docker ps -a --format "{{.Names}}" | grep -w "$CONTAINER_NAME" > /dev/null
    then
        echo "Container $CONTAINER_NAME already exists. Deleting..."

        docker stop "$CONTAINER_NAME" 2>/dev/null
        docker rm "$CONTAINER_NAME"
    fi

    echo "Creating $CONTAINER_NAME..."

    docker run -d --name "$CONTAINER_NAME" "$IMAGE"
done

echo "All 10 containers created successfully." 
Save and exit vi:
Press Esc
:wq
Press Enter
5. Step 3 – Give Execute Permission
Make the script executable:
chmod +x create_10_containers.sh
Verify permissions:
ls -l
The permissions should include x (execute), for example:
-rwxr-xr-x 1 ubuntu ubuntu ... create_10_containers.sh
6. Step 4 – Execute the Script
Run the script from the Task-3 directory:
./create_10_containers.sh
Sample output (container IDs may differ):
Creating container1...
Creating container2...
Creating container3...
Creating container4...
Creating container5...
Creating container6...
Creating container7...
Creating container8...
Creating container9...
Creating container10...
All 10 containers created successfully.
The first run may take longer if Docker needs to download the nginx image.
7. Step 5 – Verify the Containers
List all containers:
docker ps -a
You should find these names in the output:
container1
container2
container3
container4
container5
container6
container7
container8
container9
container10
The containers should normally show an Up status because nginx is running in detached mode. Container IDs and other output columns will vary.
8. Step 6 – Verify Recreation Functionality
Run the script a second time:
./create_10_containers.sh
For each existing container, the script should print a deletion message followed by a creation message. Example:
Container container1 already exists. Deleting...
Creating container1...
Container container2 already exists. Deleting...
Creating container2...
...
Container container10 already exists. Deleting...
Creating container10...
All 10 containers created successfully.
This second run demonstrates that the script detects existing containers, removes them, and recreates containers using the same names.
9. Script Explanation
Command / Element	Purpose
IMAGE="nginx"	Stores the Docker image name in a variable.
for i in {1..10}	Repeats the commands for numbers 1 through 10.
CONTAINER_NAME="container$i"	Builds the names container1 through container10.
docker ps -a --format "{{.Names}}"	Lists names of all containers, including stopped containers.
grep -w	Searches for the container name as a whole word.
docker stop	Stops the named container if it is running.
docker rm	Removes the existing container so its name can be reused.
docker run -d --name	Creates and starts a container in detached mode with the specified name.
echo	Prints status messages in the terminal.
10. Expected Result
•	10 Docker containers are created.
•	Existing containers with matching names are stopped and removed.
•	The same container names are reused.
•	The process is automated by a single shell script.
11. Important Notes / Troubleshooting
•	Docker permissions: If you see a permission-denied error, use sudo with Docker commands or configure Docker access for your lab user.
•	Image download: The first run may need an internet connection to pull nginx from the image registry.
•	Success message: The provided script prints its final success message after the loop. For production use, add error handling so Docker failures are reported instead of always printing success.
•	Container names: If unrelated containers already use container1 through container10, this script will remove them. Use it only in your own practice environment.
•	Port mapping: These nginx containers do not publish a host port. Port mapping is not required by this assignment.
12. Final Checklist
☐  Docker version checked
☐  Docker service status checked
☐  Task-3 directory created
☐  create_10_containers.sh created
☐  Execute permission added
☐  Script executed
☐  10 containers verified using docker ps -a
☐  Script run a second time to verify recreation

