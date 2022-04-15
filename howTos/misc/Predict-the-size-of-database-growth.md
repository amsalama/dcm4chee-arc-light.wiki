## Problem

The size of database growth depends on the structure of receiving studies. Studies containing many DICOM objects
(e.g. CT/MR studies with legacy single-frame CT/MR Images) correlate with more database records and therefore a larger
database growth per study - but a lesser database growth per archived DICOM object - compared with studies with few
DICOM objects (e.g. DX studies).

Also the reduction of the size of the database by purging database records for individual DICOM objects, relying on
metadata objects for individual series stored on a storage system externally from the database, is greater for
studies containing many DICOM objects.

## Solution

Send a representative set of studies to a test installation of the archive and gauge the database size before and
after purging of database records for individual DICOM objects.

## Instructions

1. Install a [dockerized](Running-on-Docker) version of the archive according [[Run minimum set of archive services on a single host]].

2. Determine initial database size

    Invoke [psql - PostgreSQL interactive terminal](https://www.postgresql.org/docs/current/static/app-psql.html)
    in the database container connecting to the archive database: 
    ```bash
    $ docker exec -it db-container-name psql pacsdb pacs
    psql (10.0)
    Type "help" for help.
    ```
    
    List size of archive database:
    ```console
    pacsdb=# \l+ pacsdb
                                                   List of databases
      Name  |  Owner   | Encoding |  Collate   |   Ctype    | Access privileges | Size  | Tablespace | Description 
    --------+----------+----------+------------+------------+-------------------+-------+------------+-------------
     pacsdb | postgres | UTF8     | en_US.utf8 | en_US.utf8 |                   | 10 MB | pg_default | 
    (1 row)
    ```

3. Send representative set of studies to the archive

    E.g.:
    ```bash
    $ storescu -c DCM4CHEE@localhost:11112 ~/testdata/MESA-storage-A_11_5_0
    $ storescu -c DCM4CHEE@localhost:11112 ~/testdata/MESA-storage-B_10_11_0
    ```
    ```console
    pacsdb=# select count(*) from patient;
     count 
    -------
        62
    (1 row)
    ```
    ```console
    pacsdb=# select count(*) from study;
     count 
    -------
        68
    (1 row)
    ```
    ```console
    pacsdb=# select count(*) from series;
     count 
    -------
       118
    (1 row)
    ```
    ```console
    pacsdb=# select count(*) from instance;
     count 
    -------
      1462
    (1 row)
    ```

4. Garbage-collect database and list size

    ```console
    pacsdb=# vacuum full;
    VACUUM
    pacsdb=# \l+ pacsdb
                                                   List of databases
      Name  |  Owner   | Encoding |  Collate   |   Ctype    | Access privileges | Size  | Tablespace | Description 
    --------+----------+----------+------------+------------+-------------------+-------+------------+-------------
     pacsdb | postgres | UTF8     | en_US.utf8 | en_US.utf8 |                   | 13 MB | pg_default | 
    (1 row)
    ```

    The difference to the initial data base size is the actual size of the database growth by the stored studies.
    E.g.: `13 MB - 10 MB = 3 MB`.

5. Create metadata objects for individual series

    Clone _Archive Device_ child _Storage Descriptor_ `fs1`:

   ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/clone-f1-storage.png)
    
    Change _Storage ID_ and _Storage URI_ of cloned  _Storage Descriptor_ to `series-metadata` and
    `file:///storage/series-metadata/`:

   ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/series-metadata-storage.png)
    
    Set _Archive Device_ attributes _Series Metadata Storage ID_ to `series-metadata` and
    _Update Series Metadata Polling Interval_ to 1 minute:

   ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/series-metadata.png)
    
    Trigger creation of Series Metadata by
    ```console
    pacsdb=# update series set metadata_update_time=current_timestamp;
    UPDATE 118
    ```
    
    Verify if the creation metadata for all series is completed by
    ```console
    pacsdb=# select count(*) from series where metadata_update_time is not null;
     count 
    -------
         0
    (1 row)
    ```

    Verify size of created metadata files
    ```console
    $ du -s --si /var/local/dcm4chee-arc/storage/series-metadata
    3,3M	/var/local/dcm4chee-arc/storage/series-metadata
    ```

6. Purge Instance records

    Set _Archive Device_ attribute _Purge Instance Records Polling Interval_ to 1 minute:

   ![](https://raw.githubusercontent.com/wiki/dcm4che/dcm4chee-arc-light/images/purge-instance-records-polling-interval.png)
    
    Trigger purging of instance records by
    ```console
    pacsdb=# update series set inst_purge_time=current_timestamp;
    UPDATE 118
    ```
    Verify if the purging of instance records is completed by
    ```console
    pacsdb=# select count(*) from instance;
     count 
    -------
         0
    (1 row)
    ```

7. Garbage-collect database and list size

    ```console
    pacsdb=# vacuum full;
    VACUUM
    pacsdb=# \l+ pacsdb
                                               List of databases
      Name  |  Owner   | Encoding |  Collate   |   Ctype    | Access privileges | Size  | Tablespace | Description 
    --------+----------+----------+------------+------------+-------------------+-------+------------+-------------
     pacsdb | postgres | UTF8     | en_US.utf8 | en_US.utf8 |                   | 11 MB | pg_default | 
    (1 row)
    ```

    So the purging of the instance records reduced the database growth by the stored studies to `11 MB - 10 MB = 1 MB`.
