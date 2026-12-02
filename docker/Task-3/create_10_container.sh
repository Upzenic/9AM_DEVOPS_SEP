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
