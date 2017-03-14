Overview
--------
DCM4CHEE archive has a proxy available which can be enabled to proxy requests to Kibana which is being used as an audit record repository. By enabling it, user can restrict the access to Kibana for authenticated users (in case of secured version of archive) and also ensure that requests to Kibana are always over archive as the proxy. An audit log message is recorded for this event as well.

Configuration
-------------
### Wildfly

In your undertow subsystem in the default-server section in your wildfly configuration add the following : 

````
  ..........
  ..........
  <subsystem xmlns="urn:jboss:domain:undertow:3.1">
     .........
     .........
     <server name="default-server">
		.........
		.........
          <host name="arr-proxy">
		    <location name="/" handler="welcome-content"/>
		    <filter-ref name="server-header"/>
		    <filter-ref name="x-powered-by-header"/>
          </host>
      </server>
      ........
      ........
  </subsystem>
..........
..........
````

### LDAP

You may either
- create LDIF file

            version: 1
            dn: dicomDeviceName=dcm4chee-arc,cn=Devices,cn=DICOM Configuration,dc=dcm4che,dc=org
            changetype: modify
            add: dcmAuditRecordRepositoryURL
            dcmAuditRecordRepositoryURL: http://archive2:5601

    and import it to the LDAP Server by using the _ldapmodify_ command line utility.

- or use the _Add Attribute..._ and _Add Value..._ function of [Apache Directory Studio](https://directory.apache.org/studio/) to add attributes on Archive Device level (e.g.: `dicomDeviceName=dcm4chee-arc`) in the Archive Configuration.

One may refer to [Archive Device](http://dcm4chee-arc-cs.readthedocs.io/en/latest/networking/config/archiveDevice.html#id1) to understand the description of attributes.

Go to the Control tab in archive UI and reload your Archive configuration.

### Hosts file

Add the following to your `hosts` file

               127.0.0.1       localhost
               127.0.0.1       arr-proxy

###Secured Version of this feature
This feature can be secured using Keycloak similar to the secured version of Archive UI and RESTful services. 
Before doing the below changes for Keycloak, please refer [How to Install secured version of DCM4CHEE Archive (Secure UI and Secure RESTful) Wildfly and Keycloak](https://github.com/dcm4che/dcm4chee-arc-light/wiki/How-to-Install-secured-version-of-DCM4CHEE-Archive-(Secure-UI-and-Secure-RESTful)---Wildfly-and-Keycloak)

1. Login to your Keycloak Admin Console and note down the `Public-Key` of the `Dcm4che` realm. This is needed in Step 4.

2. Create a new Client `dcm4chee-arr-proxy` in `Dcm4che` realm

            Client Id : dcm4chee-arr-proxy
            Valid Redirect UIs : http://arr-proxy:8080/*
            Admin URL : http://arr-proxy:8080/
            Access Type : Confidential
            Note down its Secret-Key under the Credentials tab (This will be required in Step 4)

3. Create a new role `auditlog` and assign this role to the `admin` user from the Role Mappings tab.

4. Run the below cli scripts to add this configuration to your wildfly.

         /subsystem=keycloak/secure-deployment=dcm4chee-arr-proxy-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arr-proxy,realm-public-key=<Public-Key>,auth-server-url=http://localhost:8080/auth)
         /subsystem=keycloak/secure-deployment=dcm4chee-arr-proxy-5.x-secure.war/credential=secret:add(value=<Secret-Key>)

      Note that for the value of `auth-server-url` you need to have the ip address or hostname of the machine on which the keycloak is running.

5. Restart your wildfly. `http://arr-proxy:8080` should now redirect you to login page. Once login is successful user is redirected to Kibana.