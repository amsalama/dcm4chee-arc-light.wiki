## Cluster [Keycloak](http://www.keycloak.org/) with [MariaDB](https://mariadb.com) using Docker

[[/uml/cluster_keycloak_with_mariadb.svg]]

s.o.:
- [Keycloak - Blog - Keycloak Cluster Setup](https://www.keycloak.org/2019/04/keycloak-cluster-setup.html)
- [Master to Master Replication between two MariaDB Servers](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers)

Note : The whole setup entitles starting two types of Databases. MariaDB shall be the database used for Keycloak backend, 
whereas Postgres shall be the database used for Archive backend.

1. Create docker-compose.env for first cluster as below : 

   ````
   STORAGE_DIR=/storage/fs1
   POSTGRES_DB=pacsdb
   POSTGRES_USER=pacs
   POSTGRES_PASSWORD=pacs
   AUTH_SERVER_URL=http://keycloak:8880/auth
   ````
   Note the `AUTH_SERVER_URL` here uses `keycloak` in its hostname. Map this to IP Address of first node in your 
   `/etc/hosts` file. This is done in order to partially simulate a loadbalancer for two clusters.
   
2. ##### Start in first cluster : LDAP and MariaDB 

    Start the first LDAP and MariaDB server container on one node with activated binary log via [Docker Compose](https://docs.docker.com/compose)
    
    ```console
    docker-compose -f node1a.yml up -d
    ```
    with sample `node1a.yml`:
    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.48-19.1
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d   
      mariadb:
        image: mariadb:10.4
        ports:
          - "3306:3306"
        environment:
          MYSQL_ROOT_PASSWORD: verys3cret
          MYSQL_DATABASE: keycloak
          MYSQL_USER: keycloak
          MYSQL_PASSWORD: keycloak
        command:
          - "--log-bin"
          - "--log-basename=node1"
          - "--server-id=1"
          - "--replicate-do-db=keycloak"
          - "--auto_increment_increment=2"
          - "--auto_increment_offset=1"
        volumes:
              - /etc/localtime:/etc/localtime:ro
              - /etc/timezone:/etc/timezone:ro
              - /var/local/dcm4chee-arc/mysql:/var/lib/mysql
    ```

3. Proceed with steps [Create Replication User](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers#create-a-replication-user) 
and [Getting Binary Log Co-ordinates](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers#getting-the-binary-log-co-ordinates) 
for the MariaDB in first cluster.

4. Create docker-compose.env for second cluster as below : 

   ````
   STORAGE_DIR=/storage/fs1
   POSTGRES_DB=pacsdb
   POSTGRES_USER=pacs
   POSTGRES_PASSWORD=pacs
   AUTH_SERVER_URL=http://keycloak:8880/auth
   ````

5. ##### Start in second cluster : LDAP and MariaDB 

    Start the second LDAP and MariaDB server container on one node with activated binary log via [Docker Compose](https://docs.docker.com/compose)
    
    ```console
    docker-compose -f node2a.yml up -d
    ```
    with sample `node2a.yml`:
    ```yaml
    version: "3"
    services:
      ldap:
        image: dcm4che/slapd-dcm4chee:2.4.48-19.1
        ports:
          - "389:389"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/ldap:/var/lib/ldap
          - /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d   
      mariadb:
        image: mariadb:10.4
        ports:
          - "3306:3306"
        environment:
          MYSQL_ROOT_PASSWORD: verys3cret
          MYSQL_DATABASE: keycloak
          MYSQL_USER: keycloak
          MYSQL_PASSWORD: keycloak
        command:
          - "--log-bin"
          - "--log-basename=node1"
          - "--server-id=1"
          - "--replicate-do-db=keycloak"
          - "--auto_increment_increment=2"
          - "--auto_increment_offset=1"
        volumes:
              - /etc/localtime:/etc/localtime:ro
              - /etc/timezone:/etc/timezone:ro
              - /var/local/dcm4chee-arc/mysql:/var/lib/mysql
    ```

6. Proceed with steps [Create a Replication User on second MariaDB instance](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers#create-a-replication-user-on-second-mariadb-instance), 
[Connect second MariaDB instance as Slave to first MariaDB instance as Master](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers#connect-second-mariadb-instance-as-slave-to-first-mariadb-instance-as-master) 
and [Getting the Binary Log Co-ordinates on second MariaDB instance](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers#getting-the-binary-log-co-ordinates-on-second-mariadb-instance) 
for the MariaDB in second cluster.

7. Next [Connect first MariaDB instance as Slave to second MariaDB instance as Master](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Master-to-Master-Replication-between-two-MariaDB-Servers#connect-first-mariadb-instance-as-slave-to-second-mariadb-instance-as-master)

8. ##### Start in first cluster : Keycloak, Postgres (as DB for archive) & Archive containers

    Start the first Keycloak, Postgres and Archive server containers via [Docker Compose](https://docs.docker.com/compose)
    Replace `IP-OF-FIRST-HOST` and `IP-OF-SECOND-HOST` with the respective IP Addresses / Hostnames, as required.
    
    ```console
    docker-compose -f node1b.yml up -d
    ```
    with sample `node1b.yml`:
    ```yaml
    version: "3"
    services:
      keycloak:
        image: dcm4che/keycloak:8.0.0
        ports:
          - "8880:8880"
          - "8843:8843"
          - "8990:8990"
          - "8993:8993"
          - "7600:7600"
        environment:
          DB_VENDOR: mysql
          JGROUPS_DISCOVERY_EXTERNAL_IP: IP-OF-FIRST-HOST
          JGROUPS_DISCOVERY_PROTOCOL: TCPPING
          JGROUPS_DISCOVERY_INITIAL_HOSTS: "IP-OF-SECOND-HOST[7600],IP-OF-FIRST-HOST[7600]"
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          MANAGEMENT_HTTPS_PORT: 8993
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      db:
        image: dcm4che/postgres-dcm4chee:10.10-19
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.19.1-secure
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "9993:9993"
          - "11112:11112"
          - "2575:2575"
        env_file: docker-compose.env
        environment:
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: db:5432
        depends_on:
          - keycloak
          - db
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ```
 
9. ##### Start in second cluster : Keycloak, Postgres (as DB for archive) & Archive containers

    Start the second Keycloak, Postgres and Archive server containers via [Docker Compose](https://docs.docker.com/compose)
    Replace `IP-OF-FIRST-HOST` and `IP-OF-SECOND-HOST` with the respective IP Addresses / Hostnames, as required.
    
    ```console
    docker-compose -f node2b.yml up -d
    ```
    with sample `node2b.yml`:
    ```yaml
    version: "3"
    services:
      keycloak:
        image: dcm4che/keycloak:8.0.0
        ports:
          - "8880:8880"
          - "8843:8843"
          - "8990:8990"
          - "8993:8993"
          - "7600:7600"
        environment:
          DB_VENDOR: mysql
          JGROUPS_DISCOVERY_EXTERNAL_IP: IP-OF-SECOND-HOST
          JGROUPS_DISCOVERY_PROTOCOL: TCPPING
          JGROUPS_DISCOVERY_INITIAL_HOSTS: "IP-OF-FIRST-HOST[7600],IP-OF-SECOND-HOST[7600]"
          HTTP_PORT: 8880
          HTTPS_PORT: 8843
          MANAGEMENT_HTTP_PORT: 8990
          MANAGEMENT_HTTPS_PORT: 8993
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/keycloak:/opt/keycloak/standalone
      db:
        image: dcm4che/postgres-dcm4chee:10.10-19
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "5432:5432"
        env_file: docker-compose.env
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/db:/var/lib/postgresql/data
      arc:
        image: dcm4che/dcm4chee-arc-psql:5.19.1-secure
        logging:
          driver: json-file
          options:
            max-size: "10m"
        ports:
          - "8080:8080"
          - "8443:8443"
          - "9990:9990"
          - "9993:9993"
          - "11112:11112"
          - "2575:2575"
        env_file: docker-compose.env
        environment:
          WILDFLY_CHOWN: /opt/wildfly/standalone /storage
          WILDFLY_WAIT_FOR: db:5432
        depends_on:
          - keycloak
          - db
        volumes:
          - /etc/localtime:/etc/localtime:ro
          - /etc/timezone:/etc/timezone:ro
          - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
          - /var/local/dcm4chee-arc/storage:/storage
    ``` 

10. Once the Archive and Keycloak containers are up and running, verify in the Keycloak server logs on both clusters, that 
they have discovered each other. Eg.

    ````
    2019-11-19 13:10:29,418 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,421 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN100000: Node 49ef06a52619 joined the cluster
    2019-11-19 13:10:29,424 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,424 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN100000: Node 49ef06a52619 joined the cluster
    2019-11-19 13:10:29,424 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,425 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN100000: Node 49ef06a52619 joined the cluster
    2019-11-19 13:10:29,425 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,426 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN100000: Node 49ef06a52619 joined the cluster
    2019-11-19 13:10:29,426 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,427 INFO  [org.infinispan.CLUSTER] (thread-4,null,null) ISPN100000: Node 49ef06a52619 joined the cluster 
    ```` 
   
    ````
    2019-11-19 13:10:29,410 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,411 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN100000: Node 49eb1174ca9d joined the cluster
    2019-11-19 13:10:29,411 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,411 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN100000: Node 49eb1174ca9d joined the cluster
    2019-11-19 13:10:29,411 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,412 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN100000: Node 49eb1174ca9d joined the cluster
    2019-11-19 13:10:29,412 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,412 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN100000: Node 49eb1174ca9d joined the cluster
    2019-11-19 13:10:29,412 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN000093: Received new, MERGED cluster view for channel ejb: MergeView::[49ef06a52619|3] (2) [49ef06a52619, 49eb1174ca9d], 2 subgroups: [49eb1174ca9d|0] (1) [49eb1174ca9d], [49ef06a52619|2] (1) [49ef06a52619]
    2019-11-19 13:10:29,413 INFO  [org.infinispan.CLUSTER] (thread-13,ejb,49ef06a52619) ISPN100000: Node 49eb1174ca9d joined the cluster
    ````

11. Sign in with User/Password `admin/admin` at the Realm Admin Console of first Keycloak at `https://<docker-host1>:8843/auth/admin/dcm4che/console`, 
replace `<docker-host1>` by the hostname of the docker host where first cluster Keycloak is running. 
If you changed the default realm name: `dcm4che` by environment variable `REALM_NAME` for the Keycloak and the Archive 
Container, you also have to replace dcm4che by the that value in the URL.

12. By default, the Keycloak container startup is done in a way which uses `LDAP` as `User Federation` and LDAP container 
is also initialized with imported users. For this case of clustering we shall not need the LDAP as User Federation as the 
users shall be saved in MariaDB backend clusters. In order to disable Keycloak using LDAP 
    - Go to the User Federation and turn OFF the `Sync Registrations` and create a new user. Set Credentials to this user 
    and map all roles to it. 
    
    [[/images/keycloak-realm-management-roles.png]]
    
    - Logout of the `admin/admin` user and login with the new user. Go to `User Federation` and `Disable` the `User Federation` `ldap`.  

13. [Register the Archive UI as OIDC client in first Keycloak](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Run-secured-archive-services-on-a-single-host#register-the-archive-ui-as-oidc-client-in-keycloak) 
Add Valid Redirect URIs also of the second archive.

14. Sign in with User/Password of new user at the Realm Admin Console of second Keycloak at `https://<docker-host2>:8843/auth/admin/dcm4che/console`, 
replace `<docker-host2>` by the hostname of the docker host where second cluster Keycloak is running. If you changed the 
default realm name: `dcm4che` by environment variable `REALM_NAME` for the Keycloak and the Archive Container, you also 
have to replace dcm4che by the that value in the URL. Go to `Clients` and you shall see the Client `dcm4chee-arc-ui` created 
in first Keycloak reflects here.

15. Access first archive UI with the new user. You shall be able to see the Study page. Access to second archive UI, 
is currently limited, since we have not used a loadbalancer before the two clusters. Alternatively, one can verify token 
of first Keycloak to be working on second Keycloak using curl and REST services as shown below : 

    - Use curl to access token from first Keycloak using the new user credentials
    ````
    curl -k --data "grant_type=password&client_id=dcm4chee-arc-ui&username=vrinda&password=vrinda" http://keycloak:8880/auth/realms/dcm4che/protocol/openid-connect/token
    
    {"access_token":"eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI2dDY3THdObDdKcmV1akF0SUVJUEhCaUVhSlEzTVlHQmo5U0tWUk9FS05FIn0.eyJqdGkiOiJjMTliNjI1Yi1kMWI3LTRjNmMtOTJiMC1kNjlhZTY2MmEwNjgiLCJleHAiOjE1NzQwOTY1OTQsIm5iZiI6MCwiaWF0IjoxNTc0MDk2Mjk0LCJpc3MiOiJodHRwOi8va2V5Y2xvYWs6ODg4MC9hdXRoL3JlYWxtcy9kY200Y2hlIiwiYXVkIjpbInJlYWxtLW1hbmFnZW1lbnQiLCJhY2NvdW50Il0sInN1YiI6IjJjZjIwZDBmLTI2YjUtNDMzZi05NTE4LTQ0YjI0NDQ3OTA3MSIsInR5cCI6IkJlYXJlciIsImF6cCI6ImRjbTRjaGVlLWFyYy11aSIsImF1dGhfdGltZSI6MCwic2Vzc2lvbl9zdGF0ZSI6IjllYjk4M2IxLWJjM2EtNDc5Ny04YzdhLTZmMmQzNzM2ZWZkYyIsImFjciI6IjEiLCJhbGxvd2VkLW9yaWdpbnMiOlsiaHR0cDovLzE5Mi4xNjguMi4yMjQ6ODA4MCJdLCJyZWFsbV9hY2Nlc3MiOnsicm9sZXMiOlsiQURNSU5JU1RSQVRPUiIsImF1ZGl0bG9nIiwib2ZmbGluZV9hY2Nlc3MiLCJhZG1pbiIsInVtYV9hdXRob3JpemF0aW9uIiwidXNlciJdfSwicmVzb3VyY2VfYWNjZXNzIjp7InJlYWxtLW1hbmFnZW1lbnQiOnsicm9sZXMiOlsidmlldy1yZWFsbSIsInZpZXctaWRlbnRpdHktcHJvdmlkZXJzIiwibWFuYWdlLWlkZW50aXR5LXByb3ZpZGVycyIsImltcGVyc29uYXRpb24iLCJyZWFsbS1hZG1pbiIsImNyZWF0ZS1jbGllbnQiLCJtYW5hZ2UtdXNlcnMiLCJxdWVyeS1yZWFsbXMiLCJ2aWV3LWF1dGhvcml6YXRpb24iLCJxdWVyeS1jbGllbnRzIiwicXVlcnktdXNlcnMiLCJtYW5hZ2UtZXZlbnRzIiwibWFuYWdlLXJlYWxtIiwidmlldy1ldmVudHMiLCJ2aWV3LXVzZXJzIiwidmlldy1jbGllbnRzIiwibWFuYWdlLWF1dGhvcml6YXRpb24iLCJtYW5hZ2UtY2xpZW50cyIsInF1ZXJ5LWdyb3VwcyJdfSwiYWNjb3VudCI6eyJyb2xlcyI6WyJtYW5hZ2UtYWNjb3VudCIsIm1hbmFnZS1hY2NvdW50LWxpbmtzIiwidmlldy1wcm9maWxlIl19fSwic2NvcGUiOiJlbWFpbCBwcm9maWxlIiwiZW1haWxfdmVyaWZpZWQiOmZhbHNlLCJwcmVmZXJyZWRfdXNlcm5hbWUiOiJ2cmluZGEifQ.h85cIbOdBotMyG7IV2n3WH54FKwRkl1as-r4adVGDy5dn91hTJu_e6ZcnQf0B9x-D6FpAIcoRipq3eMB3aq8qz7o1H-3-LQY8qEN8_FrEHmrAWxaXHHfEQ-RCf9UhmPqFBvLMzOajAXAAxWpKSXTG5mPKd_aXypneyMt1YO041nJ5WEsvzp-YNUfeLPAR2GyR4nLfxEljf5xXo2dzpDNgpYy8jF-w6paB37uHMgnLODXdg3RLCOwd9SVn7LLTZW0wczJATkQRwOeqSVLH0VYE8DknA81kJhb7KMUGP-kA_HTB1nxn_BEC4CoG9HwalnJBa18ISI7cxWDVraovEZ7Lw","expires_in":300,"refresh_expires_in":1800,"refresh_token":"eyJhbGciOiJIUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICIyYzkwYjZlOS0xOGI2LTQyYWQtODk1Yy0zOWIyMTU4NDg1NGEifQ.eyJqdGkiOiJkZjI5MDI2ZC0yNjZjLTQwNGUtOWZlMy0zYjVmODhkYzVhNjciLCJleHAiOjE1NzQwOTgwOTQsIm5iZiI6MCwiaWF0IjoxNTc0MDk2Mjk0LCJpc3MiOiJodHRwOi8va2V5Y2xvYWs6ODg4MC9hdXRoL3JlYWxtcy9kY200Y2hlIiwiYXVkIjoiaHR0cDovL2tleWNsb2FrOjg4ODAvYXV0aC9yZWFsbXMvZGNtNGNoZSIsInN1YiI6IjJjZjIwZDBmLTI2YjUtNDMzZi05NTE4LTQ0YjI0NDQ3OTA3MSIsInR5cCI6IlJlZnJlc2giLCJhenAiOiJkY200Y2hlZS1hcmMtdWkiLCJhdXRoX3RpbWUiOjAsInNlc3Npb25fc3RhdGUiOiI5ZWI5ODNiMS1iYzNhLTQ3OTctOGM3YS02ZjJkMzczNmVmZGMiLCJyZWFsbV9hY2Nlc3MiOnsicm9sZXMiOlsiQURNSU5JU1RSQVRPUiIsImF1ZGl0bG9nIiwib2ZmbGluZV9hY2Nlc3MiLCJhZG1pbiIsInVtYV9hdXRob3JpemF0aW9uIiwidXNlciJdfSwicmVzb3VyY2VfYWNjZXNzIjp7InJlYWxtLW1hbmFnZW1lbnQiOnsicm9sZXMiOlsidmlldy1yZWFsbSIsInZpZXctaWRlbnRpdHktcHJvdmlkZXJzIiwibWFuYWdlLWlkZW50aXR5LXByb3ZpZGVycyIsImltcGVyc29uYXRpb24iLCJyZWFsbS1hZG1pbiIsImNyZWF0ZS1jbGllbnQiLCJtYW5hZ2UtdXNlcnMiLCJxdWVyeS1yZWFsbXMiLCJ2aWV3LWF1dGhvcml6YXRpb24iLCJxdWVyeS1jbGllbnRzIiwicXVlcnktdXNlcnMiLCJtYW5hZ2UtZXZlbnRzIiwibWFuYWdlLXJlYWxtIiwidmlldy1ldmVudHMiLCJ2aWV3LXVzZXJzIiwidmlldy1jbGllbnRzIiwibWFuYWdlLWF1dGhvcml6YXRpb24iLCJtYW5hZ2UtY2xpZW50cyIsInF1ZXJ5LWdyb3VwcyJdfSwiYWNjb3VudCI6eyJyb2xlcyI6WyJtYW5hZ2UtYWNjb3VudCIsIm1hbmFnZS1hY2NvdW50LWxpbmtzIiwidmlldy1wcm9maWxlIl19fSwic2NvcGUiOiJlbWFpbCBwcm9maWxlIn0.fMxrTxSkmztvz9JbRm1cRrRmkQZ8RrONl1n-pKYnAEs","token_type":"bearer","not-before-policy":0,"session_state":"9eb983b1-bc3a-4797-8c7a-6f2d3736efdc","scope":"email profile"} 
    ````
    - Use the value of `access_token` in REST service to second archive. (Replace `IP-OF-SECOND-HOST` with IP Address of second cluster archive
    ````
    curl -v -H "Authorization: Bearer eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lkIiA6ICI2dDY3THdObDdKcmV1akF0SUVJUEhCaUVhSlEzTVlHQmo5U0tWUk9FS05FIn0.eyJqdGkiOiJjMTliNjI1Yi1kMWI3LTRjNmMtOTJiMC1kNjlhZTY2MmEwNjgiLCJleHAiOjE1NzQwOTY1OTQsIm5iZiI6MCwiaWF0IjoxNTc0MDk2Mjk0LCJpc3MiOiJodHRwOi8va2V5Y2xvYWs6ODg4MC9hdXRoL3JlYWxtcy9kY200Y2hlIiwiYXVkIjpbInJlYWxtLW1hbmFnZW1lbnQiLCJhY2NvdW50Il0sInN1YiI6IjJjZjIwZDBmLTI2YjUtNDMzZi05NTE4LTQ0YjI0NDQ3OTA3MSIsInR5cCI6IkJlYXJlciIsImF6cCI6ImRjbTRjaGVlLWFyYy11aSIsImF1dGhfdGltZSI6MCwic2Vzc2lvbl9zdGF0ZSI6IjllYjk4M2IxLWJjM2EtNDc5Ny04YzdhLTZmMmQzNzM2ZWZkYyIsImFjciI6IjEiLCJhbGxvd2VkLW9yaWdpbnMiOlsiaHR0cDovLzE5Mi4xNjguMi4yMjQ6ODA4MCJdLCJyZWFsbV9hY2Nlc3MiOnsicm9sZXMiOlsiQURNSU5JU1RSQVRPUiIsImF1ZGl0bG9nIiwib2ZmbGluZV9hY2Nlc3MiLCJhZG1pbiIsInVtYV9hdXRob3JpemF0aW9uIiwidXNlciJdfSwicmVzb3VyY2VfYWNjZXNzIjp7InJlYWxtLW1hbmFnZW1lbnQiOnsicm9sZXMiOlsidmlldy1yZWFsbSIsInZpZXctaWRlbnRpdHktcHJvdmlkZXJzIiwibWFuYWdlLWlkZW50aXR5LXByb3ZpZGVycyIsImltcGVyc29uYXRpb24iLCJyZWFsbS1hZG1pbiIsImNyZWF0ZS1jbGllbnQiLCJtYW5hZ2UtdXNlcnMiLCJxdWVyeS1yZWFsbXMiLCJ2aWV3LWF1dGhvcml6YXRpb24iLCJxdWVyeS1jbGllbnRzIiwicXVlcnktdXNlcnMiLCJtYW5hZ2UtZXZlbnRzIiwibWFuYWdlLXJlYWxtIiwidmlldy1ldmVudHMiLCJ2aWV3LXVzZXJzIiwidmlldy1jbGllbnRzIiwibWFuYWdlLWF1dGhvcml6YXRpb24iLCJtYW5hZ2UtY2xpZW50cyIsInF1ZXJ5LWdyb3VwcyJdfSwiYWNjb3VudCI6eyJyb2xlcyI6WyJtYW5hZ2UtYWNjb3VudCIsIm1hbmFnZS1hY2NvdW50LWxpbmtzIiwidmlldy1wcm9maWxlIl19fSwic2NvcGUiOiJlbWFpbCBwcm9maWxlIiwiZW1haWxfdmVyaWZpZWQiOmZhbHNlLCJwcmVmZXJyZWRfdXNlcm5hbWUiOiJ2cmluZGEifQ.h85cIbOdBotMyG7IV2n3WH54FKwRkl1as-r4adVGDy5dn91hTJu_e6ZcnQf0B9x-D6FpAIcoRipq3eMB3aq8qz7o1H-3-LQY8qEN8_FrEHmrAWxaXHHfEQ-RCf9UhmPqFBvLMzOajAXAAxWpKSXTG5mPKd_aXypneyMt1YO041nJ5WEsvzp-YNUfeLPAR2GyR4nLfxEljf5xXo2dzpDNgpYy8jF-w6paB37uHMgnLODXdg3RLCOwd9SVn7LLTZW0wczJATkQRwOeqSVLH0VYE8DknA81kJhb7KMUGP-kA_HTB1nxn_BEC4CoG9HwalnJBa18ISI7cxWDVraovEZ7Lw" -X GET 'http://IP-OF-SECOND-HOST:8080/dcm4chee-arc/devicename' 
    
     < HTTP/1.1 200 OK
     < Expires: 0
     < Cache-Control: no-cache
     < Access-Control-Allow-Headers: origin, content-type, accept, authorization
     < Pragma: no-cache
     < Date: Mon, 18 Nov 2019 16:58:27 GMT
     < Connection: keep-alive
     < Access-Control-Allow-Origin: *
     < Access-Control-Allow-Credentials: true
     < Transfer-Encoding: chunked
     < Content-Type: application/json
     < Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS, HEAD
     < 
     * Connection #0 to host 192.168.2.145 left intact
     {"dicomDeviceName":"test-arc","super-user-role":"admin"} 
    ```` 