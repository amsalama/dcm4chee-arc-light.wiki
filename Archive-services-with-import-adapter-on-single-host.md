# Archive services with import adapter on single host

Configuration based on [[Run minimum set of archive services on a single host]] to run dcm4chee-arc-light with [import adapter](https://github.com/GoogleCloudPlatform/healthcare-dicom-dicomweb-adapter) to perform connectivity with [Cloud Healthcare API](https://cloud.google.com/healthcare)

## [Docker Compose](https://docs.docker.com/compose)

1. ##### Specify the services in a configuration file `docker-compose.yml` (e.g.):

    ```yaml
    version: "3"
	services:
	  ldap:
	    image: dcm4che/slapd-dcm4chee:2.4.48-21.0
	    logging:
	      driver: json-file
	      options:
	        max-size: "10m"
	    ports:
	      - "389:389"
	      - "636:636"
	    env_file: docker-compose.env
	    volumes:
	      - /etc/localtime:/etc/localtime:ro
	      - /etc/timezone:/etc/timezone:ro
	      - /var/local/dcm4chee-arc/ldap:/var/lib/openldap/openldap-data
	      - /var/local/dcm4chee-arc/slapd.d:/etc/openldap/slapd.d
	      - ./adapter-config.ldif:/var/local/adapter-config.ldif
	  db:
	    image: dcm4che/postgres-dcm4chee:12.2-22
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
	    image: dcm4che/dcm4chee-arc-psql:5.22.0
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
	      - "2762:2762"
	      - "2575:2575"
	      - "12575:12575"
	    env_file: docker-compose.env
	    environment:
	      WILDFLY_CHOWN: /opt/wildfly/standalone /storage
	      WILDFLY_WAIT_FOR: ldap:389 db:5432
	    depends_on:
	      - ldap
	      - db
	    volumes:
	      - /etc/localtime:/etc/localtime:ro
	      - /etc/timezone:/etc/timezone:ro
	      - /var/local/dcm4chee-arc/wildfly:/opt/wildfly/standalone
	      - /var/local/dcm4chee-arc/storage:/storage
	  adapter:
	    image: gcr.io/cloud-healthcare-containers/healthcare-api-dicom-dicomweb-adapter-import:0.1.21
	    logging:
	      driver: json-file
	      options:
	        max-size: "10m"
	    command: 
	     - '--dimse_aet=IMPORTADAPTER'
	     - '--dimse_port=2676'
	     - '--dicomweb_address=$DICOMWEB_ADDRESS'
	     - '--oauth_scopes=https://www.googleapis.com/auth/cloud-platform'
	     - '--aet_dictionary_inline="[{"name":"DCM4CHEE","host":arc,"port":11112}]"'
	     - '--verbose'
	    ports: 
	     - "2676:2676"
	    volumes:
	      - ${GOOGLE_APPLICATION_CREDENTIALS}:/credentials
	    environment:
	      GOOGLE_APPLICATION_CREDENTIALS: /credentials
	    depends_on: 
	      - arc
    ```

2. ##### Specify the ldap configuration in the file `adapter-config.ldif` alternitavly same configuration may be done in [UI](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Export-Rule) after service is started:
    ```LDIF
	version: 1
	
	dn: dicomAETitle=IMPORTADAPTER,cn=Unique AE Titles Registry,cn=DICOM Configuration,dc=dcm4che,dc=org
	objectClass: dicomUniqueAETitle
	dicomAETitle: IMPORTADAPTER
	
	dn: dicomDeviceName=IMPORTADAPTER,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	objectClass: dicomDevice
	dicomDeviceName: IMPORTADAPTER
	dicomInstalled: TRUE
	
	dn: cn=dicom,dicomDeviceName=IMPORTADAPTER,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	objectClass: dicomNetworkConnection
	cn: dicom
	dicomHostname: adapter
	dicomPort: 2676
	
	dn: dicomAETitle=IMPORTADAPTER,dicomDeviceName=IMPORTADAPTER,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	objectClass: dicomNetworkAE
	dicomAETitle: IMPORTADAPTER
	dicomNetworkConnectionReference: cn=dicom,dicomDeviceName=IMPORTADAPTER,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	dicomAssociationInitiator: TRUE
	dicomAssociationAcceptor: TRUE
	
	dn: dcmExporterID=IMPORTADAPTER,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	objectClass: dcmExporter
	dcmExporterID: IMPORTADAPTER
	dcmURI: dicom:IMPORTADAPTER
	dicomAETitle: DCM4CHEE
	dcmQueueName: Export1
	dicomDescription: IMPORTADAPTER
	
	dn: cn=Forward to IMPORT,dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
	objectClass: dcmExportRule
	cn: Forward to IMPORTADAPTER
	dcmEntity: Series
	dcmDuration: PT1M
	dcmExporterID: IMPORTADAPTER
    ```
    
3. ##### Specify the environment variables in the referenced file `docker-compose.env` (e.g.):
    ```INI
	IMPORT_LDIF=/var/local/adapter-config.ldif
	STORAGE_DIR=/storage/fs1
	POSTGRES_DB=pacsdb
	POSTGRES_USER=pacs
	POSTGRES_PASSWORD=pacs
    ```

4. ##### Specify the environment variables for adapter configuration 
    ```console
    $ export GOOGLE_APPLICATION_CREDENTIALS=#path/to/credentials.json
	$ export DICOMWEB_ADDRESS=#https://healthcare.googleapis.com/v1beta1/projects/$PROJECT/locations/$LOCATION/datasets/$DATASET/dicomStores/$STORE/dicomWeb
    ```

5. ##### Create and start the 4 containers by invoking
    ```console
    $ docker-compose -p dcm4chee up
    ```
    in the directory containing `docker-compose.yml` `adapter-config.ldif` and `docker-compose.env`.
    

### Testing

#### Required dcm4che Tools

- [stowrs](https://github.com/dcm4che/dcm4che/tree/master/dcm4che-tool/dcm4che-tool-stowrs) sends multiple dicom files or directories containing DICOM files to STOW-RS receiver at a time.

- [movescu](https://github.com/dcm4che/dcm4che/blob/master/dcm4che-tool/dcm4che-tool-movescu/README.md) implements both 
  an SCU for the Query/Retrieve Service Class and an SCP for the Storage Service Class
  

### Export rule

#### Steps

- `stowrs --url "http://localhost:8080/dcm4chee-arc/aets/DCM4CHEE/rs/studies/" /path/to/test/file.dcm`
- Open http://localhost:8080/dcm4chee-arc/ui2/#/monitoring/export
- Submit search request
- "IMPORTADAPTER" should have status "COMPLETED" in 1 minute after file is uploaded



### Retrieve from Healthcare API

#### Steps

- `movescu -c IMPORTADAPTER@localhost:2676 -m SOPInstanceUID=$UID --dest DCM4CHEE`
- Open http://localhost:8080/dcm4chee-arc/ui2/#/study/study
- Submit search request
- Expected $UID should be in search results