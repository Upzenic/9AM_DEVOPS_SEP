#!/bin/bash

cat > /usr/share/nginx/html/index.html <<EOF
<h2>Container name:${CNAME:-$(hostname)}</h2>
<h2>Container IP:$(hostname -i)</h2>
<h2>Date:$(date)</h2>
EOF
exec nginx -g 'daemon off;'
