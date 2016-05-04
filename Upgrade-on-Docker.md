## (Optional) Backup configuration
Before stopping the containers running the previous version, you may backup current configuration into a LDIF file, by
```
> $docker exec slapd-container-name sh -c 'ldapsearch -LL -xw $LDAP_ROOTPASS -Dcn=admin,$LDAP_BASE_DN -b cn=DICOM\ Configuration,$LDAP_BASE_DN | unldif.sed' > config.ldif
```

## (Optional) Backup database
Before stopping the containers running the previous version, you may backup current database into a text file, by
```
> $docker exec postgres-container-name su -c 'pg_dump $POSTGRES_DB' postgres > database.dump
```

## Stop and remove containers with previous version, e.g.:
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
Remove or rename the directory, which was mapped to /opt/wildfly/standalone, e.g.:
```
> $ sudo mv /var/local/dcm4chee-arc/wildfly /tmp
```
