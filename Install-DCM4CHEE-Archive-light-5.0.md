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
    - [OpenLDAP with slapd.conf configuration file](#openldap-with-slapdconf-configuration-file)
    - [OpenLDAP with dynamic runtime configuration](#openldap-with-dynamic-runtime-configuration)
  - [OpenDJ](#opendj)
  - [Apache DS 2.0.0](#apache-ds-200)
- [Import sample configuration into LDAP Server](#import-sample-configuration-into-ldap-server)
- [Setup WildFly](#setup-wildfly)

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

2.  Install [Apache Directory Studio 2.0.0-M9](http://directory.apache.org/studio/downloads.html) and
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
    [Apache Directory Studio 2.0.0-M9](http://directory.apache.org/studio/downloads.html)
    and create a new LDAP Connection corresponding to your LDAP Server configuration, e.g:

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
        > sed -i s/dc=example,dc=com/dc=my-domain,dc=com/ add-vendor-data.ldif

3.  If there is not already a base entry in the directory data base, import
    `$DCM4CHEE_ARC/ldap/init-baseDN.ldif` using the LDIF import function of
    Apache Directory Studio LDAP Browser.

4.  If there are not already DICOM configuration root entries in the directory
    data base, import `$DCM4CHEE_ARC/ldap/init-config.ldif` using the LDIF import
    function of Apache Directory Studio LDAP Browser.  

5.  Import `$DCM4CHEE_ARC/ldap/sample-config.ldif` using the LDIF import function
    of Apache Directory Studio LDAP Browser.

6.  Import `$DCM4CHEE_ARC/ldap/add-vendor-data.ldif` using the LDIF import function
    of Apache Directory Studio LDAP Browser to import
    `$DCM4CHEE_ARC/ldap/dcm4chee-arc-conf-data-<version>.zip` which itself contains
    XSLT stylesheets specifing attribute coercion in incoming or outgoing DICOM messages
    and mapping of HL7 fields in incoming HL7 messages. 

7.  To change the default AE Title: `DCM4CHEE`, modify the _Relative Distinguished Name_
    (RDN) of the `dicomNetworkAE` object
        
        dc=example,dc=com
        + cn=DICOM Configuration
          + cn=Devices
            + dicomDeviceName=dcm4chee-arc
                dicomAETitle=DCM4CHEE

     to

        dicomAETitle=<aet>

     You may also modify the 2 other preconfigured AE Titles: `DCM4CHEE_ADMIN` and `DCM4CHEE_TRASH`.
     `DCM4CHEE_ADMIN` is configured to provide also access to `Rejected Instances for Quality Reasons`
     and `DCM4CHEE_TRASH` to only show rejected instances.
  
7.  By Default configuration, DCM4CHEE Archive stores received objects in `/var/local/dcm4chee-arc/fs1`.


Setup WildFly
-------------

1.  Copy configuration files into the WildFly installation:

        > cp -r $DCM4CHEE_ARC/configuration/dcm4chee-arc $WILDFLY_HOME/standalone/configuration [UNIX]
        > xcopy %DCM4CHEE_ARC%\configuration\dcm4chee-arc %WILDFLY_HOME%\standalone\configuration [Windows]

    *Note*: Beside LDAP Connection configuration, the private key used in TLS connections are not stored
    in LDAP.

2.  The Java EE 7 Full Profile configuration can be used as base configuration. To preserve the original
    WildFly configuration you may copy the original configuration file for JavaEE 7 Full Profile:
    
        > cd $WILDFLY_HOME/standalone/configuration/
        > cp standalone-full.xml dcm4chee-arc.xml
    
3.  Some parts of DCM4CHEE Archive 4.5.0-SNAPSHOT need to be installed as JBoss modules:

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-module/dcm4chee-arc-jboss-modules-4.5.0-SNAPSHOT.zip

5.  Install DCM4CHE dcm4chee-arc-light libraries as Jboss module:

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-module/dcm4che-jboss-modules-<version>-dcm4chee-arc-light.zip

6.  Install JAI Image IO 1.2 libraries as JBoss module
    (needed for compression/decompression, does not work on Windows 64 bit
    and Mac OS X caused by missing native components for these platforms):

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-module/jai_imageio-jboss-modules-1.2-pre-dr-b04.zip

7.  Install QueryDSL 3.2.3 libraries as JBoss module:

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-module/querydsl-jboss-modules-4.0.3-noguava.zip

8.  Install Jclouds 1.8.1 libraries as JBoss module:

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-module/jclouds-jboss-modules-1.9.1-noguava.zip

9.  Install JDBC Driver. DCM4CHEE Archive light 5.x binary distributions do not include
    a JDBC driver for the database for license issues. You may download it from:
    -   [MySQL](http://www.mysql.com/products/connector/)
    -   [PostgreSQL]( http://jdbc.postgresql.org/)
    -   [Firebird](http://www.firebirdsql.org/en/jdbc-driver/)
    -   [DB2](http://www-306.ibm.com/software/data/db2/java/), also included in DB2 Express-C
    -   [Oracle](http://www.oracle.com/technology/software/tech/java/sqlj_jdbc/index.htm),
        also included in Oracle 11g XE)
    -   [Microsoft SQL Server](http://msdn.microsoft.com/data/jdbc/)

    The JDBC driver can be installed either as a deployment or as a core module.
    [See](https://docs.jboss.org/author/display/WFLY8/Developer+Guide#DeveloperGuide-InstalltheJDBCdriver)
    
    Installation as deployment is limited to JDBC 4-compliant driver consisting of **one** JAR.

    For installation as a core module, `$DCM4CHEE_ARC/jboss-module/jdbc-jboss-modules-1.0.0-<database>.zip`
    already provides a module definition file `module.xml`. You just need to extract the ZIP file into
    $WILDFLY_HOME and copy the JDBC Driver file(s) into the sub-directory, e.g.:

        > cd $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-module/jdbc-jboss-modules-1.0.0-db2.zip
        > cd $DB2_HOME/java
        > cp db2jcc4.jar db2jcc_license_cu.jar $WILDFLY_HOME/modules/com/ibm/db2/main/

    Verify, that the actual JDBC Driver file(s) name matches the path(s) in the provided
    `module.xml`, e.g.:

         <?xml version="1.0" encoding="UTF-8"?>
         <module xmlns="urn:jboss:module:1.1" name="com.ibm.db2">
             <resources>
                 <resource-root path="db2jcc4.jar"/>
                 <resource-root path="db2jcc_license_cu.jar"/>
             </resources>
         
             <dependencies>
                 <module name="javax.api"/>
                 <module name="javax.transaction.api"/>
             </dependencies>
         </module>


10.  Start WildFly in standalone mode with the correct configuration file:
        
        > $WILDFLY_HOME/bin/standalone.sh -c dcm4chee-arc.xml [UNIX]
        > %WILDFLY_HOME%\bin\standalone.bat -c dcm4chee-arc.xml [Windows]
   
    Verify, that JBoss started successfully, e.g.:

        ===============================================================================
        
        JBoss Bootstrap Environment
        
        JBOSS_HOME: "your jboss home"
        
        JAVA: "C:\Program Files\Java\jdk1.7.0_51\bin\java"
        
        JAVA_OPTS: "-XX:+UseCompressedOops -Dprogram.name=standalone.bat -Xms64M -Xmx512M -XX:MaxPermSize=256M 
        -Djava.net.preferIPv4Stack=true -Djboss.modules.system.pkgs=org.jboss.byteman"
        
        ===============================================================================
        
        13:04:01,146 INFO  [org.jboss.modules] (main) JBoss Modules version 1.3.0.Final
        13:04:01,348 INFO  [org.jboss.msc] (main) JBoss MSC version 1.2.0.Final
        13:04:01,412 INFO  [org.jboss.as] (MSC service thread 1-6) JBAS015899: JBoss 8.0.0.Final "JBoss" starting
        :
        13:04:02,744 INFO  [org.jboss.as] (Controller Boot Thread) JBAS015874: JBoss 8.0.0.Final "JBoss" started in 1826ms - Started 183 of 232 services (80 services are lazy, passive or on-demand)
                
    Running JBoss in domain mode should work, but was not yet tested.

15.  Add JDBC Driver into the server configuration using JBoss CLI in a new console window:

        > $WILDFLY_HOME/bin/jboss-cli.sh -c [UNIX]
        > %WILDFLY_HOME%\bin\jboss-cli.bat -c [Windows]
        [standalone@localhost:9999 /] /subsystem=datasources/jdbc-driver=<driver-name>:add(driver-name=<driver-name>,driver-module-name=<module-name>)

    You may choose any `<driver-name>` for the JDBC Driver, `<module-name>` must match the name
    defined in the module definition file `module.xml` of the JDBC driver, e.g.:

        [standalone@localhost:9999 /] /subsystem=datasources/jdbc-driver=db2:add(driver-name=db2,driver-module-name=com.ibm.db2)

    For MySQL JDBC driver with version 5.1.30+ you have to specify `driver-class-name=com.mysql.jdbc.Driver` additionally, e.g.:

        [standalone@localhost:9999 /] /subsystem=datasources/jdbc-driver=mysql:add(driver-name=mysql,driver-module-name=com.mysql,driver-class-name=com.mysql.jdbc.Driver)    

16.  Create and enable a new Data Source bound to JNDI name `java:/PacsDS` using JBoss CLI:

        [standalone@localhost:9999 /] data-source add --name=PacsDS \
        >     --driver-name=<driver-name> \
        >     --connection-url=<jdbc-url> \
        >     --jndi-name=java:/PacsDS \
        >     --user-name=<user-name> \
        >     --password=<user-password>
        [standalone@localhost:9999 /] data-source enable --name=PacsDS

    The format of `<jdbc-url>` is JDBC Driver specific, e.g.:
    -  MySQL: `jdbc:mysql://localhost:3306/<database-name>`
    -  PostgreSQL: `jdbc:postgresql://localhost:5432/<database-name>`
    -  Firebird: `jdbc:firebirdsql:localhost/3050:<database-name>`
    -  DB2: `jdbc:db2://localhost:50000/<database-name>`
    -  Oracle: `jdbc:oracle:thin:@localhost:1521:<database-name>`
    -  Microsoft SQL Server: `jdbc:sqlserver://localhost:1433;databaseName=<database-name>`

17. Create JMS Queues using JBoss CLI:

        [standalone@localhost:9999 /] jms-queue add --queue-address=mppsscu --entries=queue/mppsscu
        [standalone@localhost:9999 /] jms-queue add --queue-address=stgcmtscp --entries=queue/stgcmtscp
        [standalone@localhost:9999 /] jms-queue add --queue-address=export1 --entries=queue/export1
        [standalone@localhost:9999 /] jms-queue add --queue-address=export2 --entries=queue/export2
        [standalone@localhost:9999 /] jms-queue add --queue-address=export3 --entries=queue/export3

18. At default, DCM4CHEE Archive 5.x will assume `dcm4chee-arc` as its Device Name, used to find its
    configuration in the LDAP Server. You may specify a different Device Name by system property
    `dcm4chee-arc.DeviceName` using JBoss CLI:

        [standalone@localhost:9999 /] /system-property=dcm4chee-arc.DeviceName:add(value=<device-name>)

19. Deploy DCM4CHEE Archive 5.x using JBoss CLI, e.g.:

        [standalone@localhost:9999 /] deploy $DCM4CHEE_ARC/deploy/dcm4chee-arc-ear-5.0.0-mysql.ear

    Verify that DCM4CHEE Archive was deployed and started successfully, e.g.:

        13:52:29,110 INFO  [org.jboss.as.server.deployment] (MSC service thread 1-4) JBAS015876: Starting deployment of "dcm4chee-arc-ear-5.0.0-mysql.ear" (runtime-name: "dcm4chee-arc-ear-5.0-0-mysql.ear")
        13:52:30,000 INFO  [org.jboss.as.jpa] (MSC service thread 1-2) JBAS011401: Read persistence.xml for dcm4chee-arc
        :
        13:52:34,284 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-1) Start TCP Listener on localhost/127.0.0.1:11112
        13:52:34,284 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-2) Start TCP Listener on localhost/127.0.0.1:2575
        13:52:34,612 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-3) Start TCP Listener on localhost/127.0.0.1:2762
        13:52:34,613 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-4) Start TCP Listener on localhost/127.0.0.1:12575
        13:52:34,775 INFO  [org.JBoss.extension.undertow] (MSC service thread 1-11) JBAS017534: Registered web context: /dcm4chee-arc
        13:52:34,814 INFO  [org.jboss.as.server] (ServerService Thread Pool -- 32) JBAS018559: Deployed "dcm4chee-arc-war-4.5.0-SNAPSHOT-mysql.war" (runtime-name : "dcm4chee-arc-war-4.5.0-SNAPSHOT-mysql.war")

20. You may undeploy DCM4CHEE Archive at any time using JBoss CLI, e.g.:

        [standalone@localhost:9999 /] undeploy dcm4chee-arc-ear-5.0.0-mysql.ear

        13:59:14,861 INFO  [org.jboss.weld.deployer] (MSC service thread 1-2) JBAS016009: Stopping weld service for deployment dcm4chee-arc-war-4.5.0-SNAPSHOT-mysql.war
        13:59:14,863 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-1) Stop TCP Listener on localhost/127.0.0.1:11112
        13:59:14,864 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-4) Stop TCP Listener on localhost/127.0.0.1:12575
        13:59:14,864 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-3) Stop TCP Listener on localhost/127.0.0.1:2762
        13:59:14,864 INFO  [org.dcm4che3.net.Connection] (EE-ManagedExecutorService-default-Thread-2) Stop TCP Listener on localhost/127.0.0.1:2575
        ..
        13:59:14,895 INFO  [org.jboss.as.jpa] (ServerService Thread Pool -- 74) JBAS011410: Stopping Persistence Unit (phase 1 of 2) Service 'dcm4chee-arc-ear-5.0.0-mysql.ear#dcm4chee-arc'
        13:59:14,927 INFO  [org.jboss.as.server.deployment] (MSC service thread 1-14) JBAS015877: Stopped deployment dcm4chee-arc-ear-5.0.0-SNAPSHOT-mysql.ear (runtime-name: dcm4chee-arc-ear-5.0.0-mysql.ear) in 110ms
        13:59:14,983 INFO  [org.jboss.as.server] (management-handler-thread - 2) JBAS018558: Undeployed "dcm4chee-arc-ear-5.0.0-mysql.ear" (runtime-name: "dcm4chee-arc-ear-5.0.0-mysql.ear")
