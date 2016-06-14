## Stop and remove containers with previous version
```
> $ docker stop dcm4chee-arc postgres slapd
dcm4chee-arc
postgres
slapd

> $ docker rm -v dcm4chee-arc postgres slapd
dcm4chee-arc
postgres
slapd
```
or using [Docker Composite](https://docs.docker.com/compose/)
```
> $ docker-compose stop
Stopping dcm4cheearcpsql_dcm4chee-arc_1 ... done
Stopping dcm4cheearcpsql_slapd_1 ... done
Stopping dcm4cheearcpsql_postgres_1 ... done

> $ docker-compose rm -v
Going to remove dcm4cheearcpsql_dcm4chee-arc_1, dcm4cheearcpsql_slapd_1, dcm4cheearcpsql_postgres_1
Are you sure? [yN] y
Removing dcm4cheearcpsql_dcm4chee-arc_1 ... done
Removing dcm4cheearcpsql_slapd_1 ... done
Removing dcm4cheearcpsql_postgres_1 ... done
```

## Remove previous Wildfly configuration and deployment
Remove or rename the directory, which was mapped to `/opt/wildfly/standalone`, e.g.:
```
> $ sudo mv /var/local/dcm4chee-arc/wildfly /tmp
```

## Run new version of OpenLDAP Server and PostgreSQL Server
Run new version of OpenLDAP Server and PostgreSQL Server, mounting the same host directories as used with
the previous version, e.g.:
```
> $docker run --name slapd \
           -p 389:389 \
           -e LDAP_BASE_DN=dc=dcm4che,dc=org \
           -e LDAP_ORGANISATION=dcm4che.org \
           -e LDAP_ROOTPASS=secret \
           -e LDAP_CONFIGPASS=secret \
           -e DEVICE_NAME=dcm4chee-arc \
           -e AE_TITLE=DCM4CHEE \
           -e DICOM_HOST=dockerhost \
           -e DICOM_PORT=11112 \
           -e HL7_PORT=2575 \
           -e SYSLOG_HOST=logstash \
           -e SYSLOG_PORT=8512 \
           -e SYSLOG_PROTOCOL=UDP \
           -e STORAGE_DIR=/storage/fs1 \
           -v /var/local/dcm4chee-arc/ldap:/var/lib/ldap \
           -v /var/local/dcm4chee-arc/slapd.d:/etc/ldap/slapd.d \
           -d dcm4che/slapd-dcm4chee:5.4.0

> $docker run --name postgres \
           -p 5432:5432 \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs\
           -e POSTGRES_PASSWORD=pacs \
           -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
           -d dcm4che/postgres-dcm4chee:5.4.0
````
or using [Docker Composite](https://docs.docker.com/compose/):
```
> $ sed -e s/5.3.1/5.4.0/ -e s/5.3/5.4/ -i docker-compose.yaml

> $docker-compose up -d slapd postgres
Creating dcm4cheearcpsql_postgres_1
Creating dcm4cheearcpsql_slapd_1

```

## Update LDAP schema and configuration data
Optionally backup configuration into a LDIF file, by
```
> $docker exec slapd-container-name export-data > config_backup.ldif
```

Update LDAP schema by
```
> $docker exec slapd-container-name update-schema
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
```

Update LDAP configuration data by
```
> $docker exec slapd-container-name update-data 5.4.0
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
:
```

## Update PostgreSQL
Not needed for upgrading from a version which differs only in the third component of the version number
(e.g. from 5.4.0 to 5.4.1).

Optionally backup database into a text file, by
```
> $docker exec postgres-container-name su -c 'pg_dump $POSTGRES_DB' postgres > db_backup.sql
```
Update PostgreSQL by
```
> $docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.2-psql.sql'
ALTER TABLE
:
```

## Run new version of DCM4CHEE Archive 5
Run new version of DCM4CHEE Archive 5, mounting the same host directories as used with the previous version, e.g.:
```
> $docker run --name dcm4chee-arc \
           -p 8080:8080 \
           -p 9990:9990 \
           -p 11112:11112 \
           -p 2575:2575 \
           -e LDAP_BASE_DN=dc=dcm4che,dc=org \
           -e LDAP_ROOTPASS=secret \
           -e LDAP_CONFIGPASS=secret \
           -e DEVICE_NAME=dcm4chee-arc \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs\
           -e POSTGRES_PASSWORD=pacs \
           -e JAVA_OPTS="-Xms64m -Xmx512m -Djava.net.preferIPv4Stack=true -Djboss.modules.system.pkgs=org.jboss.byteman -Djava.awt.headless=true" \
           -e WILDFLY_CHOWN="/opt/wildfly/standalone /storage" \
           -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
           -v /var/local/dcm4chee-arc/storage:/storage \
           --link slapd:ldap \
           --link postgres:db \
           -d dcm4che/dcm4chee-arc-psql:5.4.0-secure-ui
```
or using [Docker Composite](https://docs.docker.com/compose/):
```
> $docker-compose up -d dcm4chee-arc
Creating dcm4cheearcpsql_dcm4chee-arc_1
```

## (Optional) purge docker images of previous version
```
> $docker images | grep 5.3
dcm4che/slapd-dcm4chee                                   5.3.1                 5379729cf86c        6 weeks ago         177.3 MB
dcm4che/dcm4chee-arc-psql                                5.3.1                 10d72261ff40        8 weeks ago         524.2 MB
dcm4che/postgres-dcm4chee                                5.3                   aa0f9c2d75c3        9 weeks ago         269.9 MB

> $docker rmi 5379729cf86c 10d72261ff40 aa0f9c2d75c3
Untagged: dcm4che/slapd-dcm4chee:5.3.1
Deleted: sha256:5379729cf86cfd5ed2377d34508d22e25b28187e6e7f4425757ee01c16b6d300
:

```