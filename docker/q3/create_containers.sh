#!/bin/bash
for i in {1..10}
do

  name="container$i"
    if docker ps -a | grep -w $name; then
    docker rm -f $name
  fi
  docker run -d --name $name nginx
done

