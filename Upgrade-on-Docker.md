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
           -e ARCHIVE_DEVICE_NAME=dcm4chee-arc \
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
           -d dcm4che/slapd-dcm4chee:2.4.40-7.2

> $docker run --name postgres \
           -p 5432:5432 \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs\
           -e POSTGRES_PASSWORD=pacs \
           -v /var/local/dcm4chee-arc/db:/var/lib/postgresql/data \
           -d dcm4che/postgres-dcm4chee:9.6-7
````
If using [Docker Composite](https://docs.docker.com/compose/) you have to adjust the version tags of the images
in `docker-compose.yaml` accordingly, before starting the OpenLDAP Server and PostgreSQL Server by
```
> $docker-compose up -d slapd postgres
Creating dcm4cheearcpsql_postgres_1
Creating dcm4cheearcpsql_slapd_1

```

## Update LDAP schema and configuration data
Optionally backup configuration into a LDIF file, by
```
> $docker exec slapd-container-name export-data > config_backup.ldif
```

### Update LDAP schema
```
> $docker exec slapd-container-name update-schema
modifying entry "cn={6}dcm4chee-archive,cn=schema,cn=config"
```

### Update LDAP configuration

If you did not make structural changes to the provided default configuraton - e.g. by adding/removing
Network Application Entities or by configuring multiple Archive devices - applying the provided update scripts
should be sufficient. To update from an older version than the most-recent previous version, e.g. from 5.3.0 to 5.6.0,
you have to apply the update scripts for the previous versions, e.g.:
```
> $docker exec slapd-container-name update-data 5.2.0
> $docker exec slapd-container-name update-data 5.2.1
> $docker exec slapd-container-name update-data 5.3.0
> $docker exec slapd-container-name update-data 5.3.1
> $docker exec slapd-container-name update-data 5.4.0
> $docker exec slapd-container-name update-data 5.4.1
> $docker exec slapd-container-name update-data 5.5.0
> $docker exec slapd-container-name update-data 5.5.1
> $docker exec slapd-container-name update-data 5.5.2
> $docker exec slapd-container-name update-data 5.6.0
> $docker exec slapd-container-name update-data 5.7.0
> $docker exec slapd-container-name update-data 5.7.1
```
before you can update the LDAP configuration the current version by:
```
> $docker exec slapd-container-name update-data 5.7.2
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
:
```
If you made structural changes to the provided default configuraton, you have to adjust the provided LDIF files -
extracting them from the container:
```
> $docker exec slapd-container-name su -c 'ls /etc/ldap/data/update*'
/etc/ldap/data/update-config-5.2.0.ldif
/etc/ldap/data/update-config-5.2.1.ldif
/etc/ldap/data/update-config-5.3.0.ldif
/etc/ldap/data/update-config-5.3.1.ldif
/etc/ldap/data/update-config-5.4.0.ldif
/etc/ldap/data/update-config-5.4.1.ldif
/etc/ldap/data/update-config-5.5.0.ldif
/etc/ldap/data/update-config-5.5.1.ldif
/etc/ldap/data/update-config-5.5.2.ldif
/etc/ldap/data/update-config-5.6.0.ldif
/etc/ldap/data/update-config-5.7.0.ldif
/etc/ldap/data/update-config-5.7.1.ldif
/etc/ldap/data/update-config-5.7.2.ldif
> $docker exec slapd-container-name cat /etc/ldap/data/update-config-5.7.2.ldif > /tmp/update-config-5.7.2.ldif
```
or download them from [GitHub](https://github.com/dcm4che-dockerfiles/slapd-dcm4chee/tree/master/ldap/data) -
accordingly to your changes, before applying them yourself:
```
> $docker exec -i slapd-container-name su -c 'ldapmodify -xw ${LDAP_CONFIGPASS} -D cn=admin,${LDAP_BASE_DN}' < /tmp/update-config-5.7.0.ldif'
modifying entry "dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org"
:
```

Since v5.6.0, user names and passwords for the secured version are stored in LDAP. For upgrading from
previous versions than v5.6.0 you may import default user/passwords `user/user` and `admin/admin` by

```
> $ docker exec slapd-container-name init-users
modifying entry "olcDatabase={1}hdb,cn=config"
adding new entry "ou=users,dc=dcm4che,dc=org"
adding new entry "uid=admin,ou=users,dc=dcm4che,dc=org"
adding new entry "uid=user,ou=users,dc=dcm4che,dc=org"
adding new entry "cn=admin,ou=users,dc=dcm4che,dc=org"
adding new entry "cn=user,ou=users,dc=dcm4che,dc=org"
```

## Update PostgreSQL
Not needed for upgrading from a version which differs only in the third component of the version number
(e.g. from 5.7.0 to 5.7.2).

Optionally backup database into a text file, by
```
> $docker exec postgres-container-name su -c 'pg_dump $POSTGRES_DB' postgres > db_backup.sql
```
To update from an older version than the most-recent previous version, e.g. from 5.2.x to 5.7.x, you have to
apply the update scripts for the previous versions, e.g.:
```
> $docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.3-psql.sql'
> $docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.4-psql.sql'
> $docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.5-psql.sql'
> $docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.6-psql.sql'
```
before you can update PostgreSQL to the current version by:
```
> $docker exec postgres-container-name su -c 'psql $POSTGRES_DB $POSTGRES_USER < /sql/update-5.7-psql.sql'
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
           -e ARCHIVE_DEVICE_NAME=dcm4chee-arc \
           -e POSTGRES_DB=pacsdb \
           -e POSTGRES_USER=pacs\
           -e POSTGRES_PASSWORD=pacs \
           -e JAVA_OPTS="-Xms64m -Xmx512m -XX:MetaspaceSize=96M -XX:MaxMetaspaceSize=256m -Djava.net.preferIPv4Stack=true -Djboss.modules.system.pkgs=org.jboss.byteman -Djava.awt.headless=true" \
           -e WILDFLY_CHOWN="/opt/wildfly/standalone /storage" \
           -v /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone \
           -v /var/local/dcm4chee-arc/storage:/storage \
           --link slapd:ldap \
           --link postgres:db \
           -d dcm4che/dcm4chee-arc-psql:5.7.2-secure-ui
```
or using [Docker Composite](https://docs.docker.com/compose/):
```
> $docker-compose up -d dcm4chee-arc
Creating dcm4cheearcpsql_dcm4chee-arc_1
```

## (Optional) purge docker images of previous version
```
> $docker images | grep 7.1
dcm4che/dcm4chee-arc-psql                                   5.7.1               7b8c29f70e83        8 days ago          556 MB
dcm4che/slapd-dcm4chee                                      2.4.40-7.1          71c82eaf2cd7        8 days ago          177.5 MB

> $docker rmi 7b8c29f70e83 71c82eaf2cd7
Untagged: dcm4che/dcm4chee-arc-psql:5.7.0
Untagged: dcm4che/dcm4chee-arc-psql@sha256:76ff20e70a646e29299aade71127d3fd1fdb9a287e0d6ac4a47f289976250a39
Deleted: sha256:7b8c29f70e839ecbbc1615666be35606946c7fe3b60ca4935791d8cee24686b9
:

```