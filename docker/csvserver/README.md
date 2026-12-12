./gencsv.sh 2 8
docker run -d --name csvserver -v $PWD/inputFile:/csvserver/inputdata -p 9393:9300 -e CSVSERVER_BORDER=Orange infracloudio/csvserver:latest
curl -o ./part-1-output http://localhost:9393/raw
docker logs csvserver >& part-1-logs
