Install DCM4CHEE Archive light 5.0
==================================

- [Requirements](#requirements)
- [Download and extract binary distribution package](#Download-and-extract-binary-distribution-package)
- [Initialize Database](#initialize-database)
  - [PostgreSQL](#postgresql)
  - [MySQL and MariaDB](#mysql-and-mariadb)
  - [Firebird](#firebird)
  - [DB2](#db2)
  - [Oracle](#oracle)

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
