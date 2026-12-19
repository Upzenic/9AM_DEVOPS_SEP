
#!/bin/bash

# Docker image name
IMAGE="ubuntu-ssh"

# Check whether Docker image exists
if ! docker image inspect "$IMAGE" > /dev/null 2>&1
then
    echo "Docker image $IMAGE does not exist."
    exit 1
fi

# Create 10 containers
for i in {1..10}
do
    CONTAINER="container$i"
    PORT=$((2220 + i))

    echo "Checking $CONTAINER..."

    # Check whether container already exists
    if docker container inspect "$CONTAINER" > /dev/null 2>&1
    then
        echo "$CONTAINER already exists. Deleting it..."

        docker rm -f "$CONTAINER"
    else
        echo "$CONTAINER does not exist. Creating new container..."
    fi

    # Create a new container
    docker run -d \
        --name "$CONTAINER" \
        -p "$PORT:22" \
        "$IMAGE"

    echo "$CONTAINER created successfully on port $PORT"

done

echo "All 10 containers have been created successfully!"
