Install DCM4CHEE Archive light 5.0
==================================

[[_TOC_]]

Requirements
------------
- Java SE 7 or later - tested with [OpenJDK](http://openjdk.java.net)
  and [Oracle JDK](http://java.com/en/download)
- [Wildfly 9.0.x](http://wildfly.org/downloads)
- Supported SQL Database:
  - [PostgreSQL 9.4](http://www.postgresql.org/download>)
  - [MariaDB 10.0](https://downloads.mariadb.org>)
  - [MySQL 5.7.9](http://dev.mysql.com/downloads/mysql>)
  - [Oracle 11g](http://www.oracle.com/technetwork/products/express-edition/downloads>)
  - [Firebird 2.5.4](http://www.firebirdsql.org/en/firebird-2-5>)
    (not yet tested!)
  - [DB2 10.5](http://www-01.ibm.com/software/data/db2/express/download.html>)
    (not yet tested!)
  - [Microsoft SQL Server](http://www.microsoft.com/en-us/download/details.aspx?id=29062)
    (not yet tested!)
- Supported LDAP Servers:
  - [OpenLDAP 2.4.42](http://www.openldap.org/software/download)
  - [OpenDJ 2.6.0](https://backstage.forgerock.com/#/downloads/enterprise/OpenDJ)
    (not yet tested!)
  - [Apache DS 2.0.0-M20](http://directory.apache.org/apacheds/downloads.html)
    (not yet tested!)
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

### MariaDB or MySQL
1. Create database and grant access to user::

        > mysql -u root -p<root-password>
        mysql> create database <database-name>;
        mysql> grant all on <database-name>.* to '<user-name>' identified by '<user-password>';
        mysql> quit

2. Create tables and indexes::

        > mysql -u <user-name> -p<user-password> <database-name> < $DCM4CHEE_ARC/sql/create-mysql.sql

