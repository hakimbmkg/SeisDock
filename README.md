docker-compose up -d --build

docker exec -it seiscomp7_node /bin/bash

## gui
## kill
docker exec seiscomp7_node vncserver -kill :1
docker exec -d seiscomp7_node vncserver :1 -geometry 1280x800 -depth 24 -localhost no
## restart
docker restart seiscomp7_node

## jupyter
docker exec -it seiscomp7_node jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root

## setupSeiscomp
Database Host: db
Agency ID []: DISERTASI
Datacenter ID []: bmkg
Organization string []: seismodock
EventID Prefix []: seismodock
Enable database storage [yes]: yes
 0) mysql/mariadb
      MySQL/MariaDB server.
 1) postgresql
      PostgresSQL server version 9 or later.
 2) sqlite3
      SQLite3 database.
Database backend [0]: 0
Create the SeisComP database [yes]: no
Database name [seiscomp]: seiscomp
Database hostname [localhost]: db
Database read-write user [sysop]: sysop
Database read-write password [sysop]: sysop
Database public hostname [localhost]: db
Database read-only user [sysop]: sysop
Database read-only password [sysop]: sysop
## endSetup