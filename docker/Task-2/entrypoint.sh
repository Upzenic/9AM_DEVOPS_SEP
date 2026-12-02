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
