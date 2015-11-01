Install DCM4CHEE Archive light 5.0
==================================
Content
- [Requirements](#requirements)
- [Download and extract binary distribution package](#Download-and-extract-binary-distribution-package)
- [Initialize Database](#initialize-database)
  - [PostgreSQL](#postgresql)
  - [MySQL and MariaDB](#mysql-and-mariadb)
  - [Firebird](#firebird)
  - [DB2](#db2)
  - [Oracle](#oracle)
- [Setup LDAP Server](#setup-ldap-server)
  - [OpenLDAP](#openldap)
    - [OpenLDAP with slapd.conf configuration file](#openldap-with-slapd.conf-configuration-file)
    - [OpenLDAP with dynamic runtime configuration](#openldap-with-dynamic-runtime-configuration)
  - [OpenDJ](#opendj)
  - [Apache DS 2.0.0](#apache-ds-2.0.0)
- [Import sample configuration into LDAP Server](#import-sample-configuration-into-ldap-server)

Requirements
------------
- Java SE 7 or later - tested with [OpenJDK](http://openjdk.java.net)
  and [Oracle JDK](http://java.com/en/download)
- [Wildfly 9.0.x](http://wildfly.org/downloads)
- Supported SQL Database:
  - [PostgreSQL 9.4](http://www.postgresql.org/download>)
  - [MariaDB 10.0](https://downloads.mariadb.org>)
  - [MySQL 5.7.9](http://dev.mysql.com/downloads/mysql>)
  - [Firebird 2.5.4](http://www.firebirdsql.org/en/firebird-2-5>)
  - [Oracle 11g](http://www.oracle.com/technetwork/products/express-edition/downloads>)
  - [DB2 10.5](http://www-01.ibm.com/software/data/db2/express/download.html>)
  - [Microsoft SQL Server](http://www.microsoft.com/en-us/download/details.aspx?id=29062)
    (not yet tested!)
- Supported LDAP Servers:
  - [OpenLDAP 2.4.42](http://www.openldap.org/software/download)
  - [OpenDJ 2.6.0](https://backstage.forgerock.com/#/downloads/enterprise/OpenDJ)
  - [Apache DS 2.0.0-M20](http://directory.apache.org/apacheds/downloads.html)
- LDAP Browser: [Apache Directory Studio 2.0.0-M9](https://directory.apache.org/studio/downloads.html)

Download and extract binary distribution package
------------------------------------------------
DCM4CHEE Archive 5.x binary distributions for different databases can be obtained
from [Sourceforge](https://sourceforge.net/projects/dcm4che/files/dcm4chee-arc-light5).
Extract (unzip) your chosen download to the directory of your choice.

Initialize Database
-------------------
*Note*: DCM4CHEE Archive 5.0.0 does not provide SQL scripts and utilities to
migrate DCM4CHEE Archive 2.x data base schema to DCM4CHEE Archive 5.x.

### PostgreSQL
1. Create user with permission to create databases:

        > sudo -u postgres createuser -U postgres -P -d <user-name>
        Enter password for new role: <user-password> 
        Enter it again: <user-password> 

2. Create database:

        > createdb -h localhost -U <user-name> <database-name>

3. Create tables and indexes:
       
        > psql -h localhost <database-name> <user-name> < $DCM4CHEE_ARC/sql/create-psql.sql
        > psql -h localhost <database-name> <user-name> < $DCM4CHEE_ARC/sql/create-fk-index.sql

### MySQL and MariaDB
1. Create database and grant access to user::

        > mysql -u root -p<root-password>
        mysql> create database <database-name>;
        mysql> grant all on <database-name>.* to '<user-name>' identified by '<user-password>';
        mysql> quit

2. Create tables and indexes::

        > mysql -u <user-name> -p<user-password> <database-name> < $DCM4CHEE_ARC/sql/create-mysql.sql

### Firebird
1. Create user

        > gsec -user sysdba -password <sysdba-password>
        GSEC> add <user-name> -pw <user-password>
        GSEC> quit

2. Define database name in configuration file `aliases.conf`:

        <database-name> = <database-file-path>

3. Create database, tables and indexes

        > isql-fb 
        Use CONNECT or CREATE DATABASE to specify a database
        SQL> create database 'localhost:<database-name>'
        CON> user '<user-name>' password '<user-password>';
        SQL> in DCM4CHEE_ARC/sql/create-firebird.sql;
        SQL> exit;

### DB2
1. Create database and grant authority to create tables to user (must match existing OS user)

        > sudo su db2inst1
        > db2
        db2 => create database <database-name> pagesize 16 K
        db2 => connect to <database-name>
        db2 => grant createtab on database to user <user-name>
        db2 => terminate

2. Create tables and indexes

        > su <user-name>
        Password: <user-password>
        > db2 connect to <database-name>
        > db2 -t < $DCM4CHEE_ARC/sql/create-db2.sql
        > db2 -t < $DCM4CHEE_ARC/sql/create-fk-index.sql
        > db2 terminate

### Oracle
1. Connect to Oracle and create a new tablespace

        $ sqlplus / as sysdba
        SQL> create bigfile tablespace <tablespace-name> datafile '<data-file-location>' size <size>;

        Tablespace created.

2. Create a new user with privileges for the new tablespace

        $ sqlplus / as sysdba
        SQL> create user <user-name> 
        2  identified by <user-password>
        3  default tabelspace <tablespace-name>
        4  quota unlimited on <tablespace-name>
        5  quota 50M on system;

        User created.

        SQL> grant create session to <user-name>;
        SQL> grant create table to <user-name>;
        SQL> grant create any index to <user-name>;
        SQL> grant create sequence to <user-name>;
        SQL> exit

3. Create tables and indexes

        $ sqlplus <user-name>/<user-password>
        SQL> @$DCM4CHEE_ARC/sql/create-oracle.sql
        SQL> @$DCM4CHEE_ARC/sql/create-fk-index.sql

Setup LDAP Server
-----------------
### OpenLDAP

OpenLDAP binary distributions are available for most Linux distributions and
for [Windows](http://www.userbooster.de/en/download/openldap-for-windows.aspx).

OpenLDAP can be alternatively configured by

- [slapd.conf configuration file](http://www.openldap.org/doc/admin24/slapdconfig.html)
- [dynamic runtime configuration](http://www.openldap.org/doc/admin24/slapdconf2.html)

See also [Converting old style slapd.conf file to cn=config format][1]

[1]: http://www.openldap.org/doc/admin24/slapdconf2.html#Converting%20old%20style%20{{slapd.conf}}%285%29%20file%20to%20{{cn=config}}%20format

#### OpenLDAP with slapd.conf configuration file
1.  Copy LDAP schema files for OpenLDAP from DCM4CHEE Archive distribution to
    OpenLDAP schema configuration directory:

        > cp $DCM4CHEE_ARC/ldap/schema/* /etc/openldap/schema/ [UNIX]
        > copy %DCM4CHEE_ARC%\ldap\schema\* \Program Files\OpenLDAP\schema\ [Windows]

2.  Add references to schema files in `slapd.conf`, e.g.:

        include         /etc/openldap/schema/core.schema
        include         /etc/openldap/schema/dicom.schema
        include         /etc/openldap/schema/dcm4che.schema
        include         /etc/openldap/schema/dcm4chee-archive.schema

3.  You may also change the default values for 

        suffix          "dc=my-domain,dc=com"
        rootdn          "cn=Manager,dc=my-domain,dc=com"
        rootpw          secret
   
    in `slapd.conf`.


#### OpenLDAP with dynamic runtime configuration
1.  Import LDAP schema files for OpenLDAP runtime configuration, binding as
    root user of the config backend, using OpenLDAP CL utility ldapadd, e.g.:

        > ldapadd -xW -Dcn=config -f $DCM4CHEE_ARC/ldap/slapd/dicom.ldif
        > ldapadd -xW -Dcn=config -f $DCM4CHEE_ARC/ldap/slapd/dcm4che.ldif
        > ldapadd -xW -Dcn=config -f $DCM4CHEE_ARC/ldap/slapd/dcm4chee-archive.ldif

    If you don't know the root user and its password of the config backend, you may
    look into `/etc/openldap/slap.d/cn=config/olcDatabase={0}config.ldif`:

        olcRootDN: cn=config
        olcRootPW:: VmVyeVNlY3JldA==

    and decode the base64 decoded password, e.g:

        > echo -n VmVyeVNlY3JldA== | base64 -d
        VerySecret

    If there is no `olcRootPW` entry, you may just add one.

    You may also specify the password in plan text, e.g:

        olcRootPW: VerySecret

2.  Directory Base DN and Root User DN can be modified by changing the values of
    attributes

        olcSuffix: dc=my-domain,dc=com
        olcRootDN: cn=Manager,dc=my-domain,dc=com

    of object `olcDatabase={1}hdb,cn=config` by specifing the new values in a 
    LDIF file (e.g. `modify-baseDN.ldif`)

        dn: olcDatabase={1}hdb,cn=config
        changetype: modify
        replace: olcSuffix
        olcSuffix: dc=example,dc=com
        -
        replace: olcRootDN
        olcRootDN: cn=Manager,dc=example,dc=com
        -

    and applying it using OpenLDAP CL utility ldapmodify, e.g.:

        > ldapmodify -xW -Dcn=config -f modify-baseDN.ldif

### OpenDJ
1.  Copy LDAP schema files for OpenDJ from DCM4CHEE Archive distribution to
    OpenDJ schema configuration directory:

        > cp $DCM4CHEE_ARC/ldap/opendj/* $OPENDJ_HOME/config/schema/ [UNIX]
        > copy %DCM4CHEE_ARC%\ldap\opendj\* %OPENDJ_HOME%\config\schema\ [Windows]

2.  Run OpenDJ GUI based setup utility

        > $OPENDJ_HOME/setup
    
    Log the values choosen for
    -  LDAP Listener port (1389)
    -  Root User DN (cn=Directory Manager)
    -  Root User Password (secret)
    -  Directory Base DN (dc=example,dc=com)

    needed for the LDAP connection configuration of DCM4CHEE Archive.

4. After initial setup, you may start and stop OpenDJ by

        > $OPENDJ_HOME/bin/start-ds
        > $OPENDJ_HOME/bin/stopt-ds

### Apache DS 2.0.0
1.  Install [Apache DS 2.0.0-M20](http://directory.apache.org/apacheds/downloads.html)
    on your system and start Apache DS.

2.  Install [Apache Directory Studio 2.0.0-M9](http://directory.apache.org/studio/) and
    create a new LDAP Connection with:

        Network Parameter:
            Hostname: localhost
            Port:     10398
        Authentication Parameter:
            Bind DN or user: uid=admin,ou=system
            Bind password:   secret

3.  Import LDAP schema files for Apache DS:

        $DCM4CHEE_ARC/ldap/apacheds/dicom.ldif
        $DCM4CHEE_ARC/ldap/apacheds/dcm4che.ldif
        $DCM4CHEE_ARC/ldap/apacheds/dcm4chee-storage.ldif
        $DCM4CHEE_ARC/ldap/apacheds/dcm4chee-archive.ldif

    using the LDIF import function of Apache Directory Studio LDAP Browser.

4.  You may modify the default Directory Base DN `dc=example,dc=com` by changing
    the value of attribute 

        ads-partitionsuffix: dc=example,dc=com`

    of object

        ou=config
        + ads-directoryServiceId=default
          + ou=partitions
              ads-partitionId=example
    
    using Apache Directory Studio LDAP Browser.


Import sample configuration into LDAP Server
--------------------------------------------  
1.  If not already done, install
    [Apache Directory Studio 2.0.0-M9](http://directory.apache.org/studio/) and create
    a new LDAP Connection corresponding to your LDAP Server configuration, e.g:

        Network Parameter:
            Hostname: localhost
            Port:     1398
        Authentication Parameter:
            Bind DN or user: cn=Directory Manager
            Bind password:   secret
        Browser Options:
            Base DN: dc=example,dc=com

2.  If you configured a different Directory Base DN than`dc=example,dc=com`,
    you have to replace all occurrences of `dc=example,dc=com` in LDIF files
 
        $DCM4CHEE_ARC/ldap/init-baseDN.ldif
        $DCM4CHEE_ARC/ldap/init-config.ldif
        $DCM4CHEE_ARC/ldap/sample-config.ldif

    by your Directory Base DN, e.g.:

        > cd $DCM4CHEE_ARC/ldap
        > sed -i s/dc=example,dc=com/dc=my-domain,dc=com/ init-baseDN.ldif
        > sed -i s/dc=example,dc=com/dc=my-domain,dc=com/ init-config.ldif
        > sed -i s/dc=example,dc=com/dc=my-domain,dc=com/ sample-config.ldif

3.  If there is not already a base entry in the directory data base, import
    `$DCM4CHEE_ARC/ldap/init-baseDN.ldif` using the LDIF import function of
    Apache Directory Studio LDAP Browser.

4.  If there are not already DICOM configuration root entries in the directory
    data base, import `$DCM4CHEE_ARC/ldap/init-config.ldif` using the LDIF import
    function of Apache Directory Studio LDAP Browser.  

5.  Import `$DCM4CHEE_ARC/ldap/sample-config.ldif` using the LDIF import function
    of Apache Directory Studio LDAP Browser.

6.  To change the default AE Title: `DCM4CHEE`, modify the _Relative Distinguished Name_
    (RDN) of the `dicomNetworkAE` object
        
        dc=example,dc=com
        + cn=DICOM Configuration
          + cn=Devices
            + dicomDeviceName=dcm4chee-arc
                dicomAETitle=DCM4CHEE

     to

        dicomAETitle=<aet>

     You may also modify the AE Title: `DCM4CHEE_ADMIN` of the additional AE:

        dc=example,dc=com
        + cn=DICOM Configuration
          + cn=Devices
            + dicomDeviceName=dcm4chee-arc
                dicomAETitle=DCM4CHEE_ADMIN

    which is configured to provide also Access to Rejected Instances for
    Quality Reasons.
  