Current dockerized secured version of archive comes with two pre-configured users which are saved in default H2 database provided by Keycloak overlay. But one can configure Keycloak and Open LDAP to store the user data for convenient management of users. Below points show the necessary things to be configured in Open LDAP and 'dcm4che' realm using Keycloak Admin console.

Note : Anyone using Keycloak with DCM4CHEE archive for the first time need to refer [[How to Install secured version of DCM4CHEE Archive (Secure UI and Secure RESTful) - Wildfly and Keycloak]] before following below points.

###Open LDAP configuration

1. In your Open LDAP browser i.e. Apache Directory Studio, inside _**Root DSE**_ you have _**dc=dcm4che,dc=org**_. 
Right click on this entry and select _**New Entry**_

2. In the popup window that comes next, select _**Create Entry from scratch**_ and click Next.

3. In the _**Available object classes**_ select _**organizationUnit**_ and click Add. This is now reflected in the _**Selected object classes**_, then click Next.

4. In the _**RDN**_ select _**ou**_. In the textbox beside it, type in _**users**_ and click Next.

5. In the following popup window it shows you the _**DN:ou=users,dc=dcm4che,dc=org**_. Click Finish. 

6. You now see this new sub entry _**ou=users**_ under _**dc=dcm4che,dc=org**_

###Keycloak Configuration

1. Login to your Keycloak admin console - http://localhost:8080/auth/. 
In the _**Dcm4che**_ realm go to _**User Federation**_ and click on _**Add Provider**_ and select _**ldap**_

2. On the following screen that comes up, in the _**Edit Mode**_ dropdown select _**WRITABLE**_

3. _**Sync registrations**_ turn _**ON**_

4. In the _**Vendor dropdown**_ select _**Other**_. Once this is done, most of the mandatory fields are pre-populated, which need to be kept as it is.

5. In the _**Connection URL**_ field, enter _**ldap://localhost:389**_

6. In the _**Users DN**_ field, enter _**ou=users,dc=dcm4che,dc=org**_. You may now click on _**Test connection**_ and see that it is successful or not.

7. In the _**Bind DN**_, enter _**cn=admin,dc=dcm4che,dc=org**_.
In _**Bind Credential**_ enter the password you have set for this connection. You can get these values also from properties of your connection in LDAP. You can now click on _**Test authentication**_ and see that it is successful or not.

8. Click _**Save**_. You now see the newly created provider id on top of the page. Go to the _**Mappers**_ tab and click on _**Create**_.

9. In the _**Mapper type**_, select _**Role Mappings**_. In the _**Name**_ field, enter _**role**_.

10. In the _**LDAP Roles DN**_ field, enter _**ou=users,dc=dcm4che,dc=org**_.

11. If one needs to sync the LDAP user related changes in Keycloak, then he/she can turn on the _**Periodic Full Sync**_ and the _**Periodic Changed Users Sync**_ to sync the changes done in LDAP to Keycloak. By default, Keycloak pre-populates the periodic full sync value to _**604800 (= 7 days)**_ and periodic changed users sync value to _**86400 (= 24 hours)**_.
One may change these default values as per his/her application needs. 

12. Click _**Save**_. Then next click on _**Sync Keycloak Roles to LDAP**_. Once this is done, you can go to your LDAP browser, on the root _**dc=dcm4che,dc=org**_ click Reload entry and you should see that the changes done in Keycloak are now reflected in your LDAP.

To test the above configurations, you may create a new user in Dcm4che realm using Keycloak Admin console, map a role to it. Go back to your LDAP, reload entries and check that this new user is added in LDAP and role is updated showing the member (newly created user id).

