Follow [Database](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation#initialize-database) configuration. 
Configure basic [LDAP](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation#setup-ldap-server) needed for archive.  
This page guides with new installation of secured version of archive which explains configuration related to Wildfly/Keycloak 
and additional configuration needed for LDAP.

## LDAP Configuration

1. Version 5.6.0 onwards, one may directly import the _**default-users.ldif**_ file into LDAP. This file consists of 
default _**roles**_, _**users names**_ and _**passwords**_. _**Note that either one may import `default-users.ldif` or point 15 in 
[Wildfly Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration#wildfly-configuration) 
should be followed and not both.**_ 
If you import `default-users.ldif` then one needs to also refer to the section [Keycloak User Storage Federation](#keycloak-user-storage-federation).
Import `default-users.ldif` containing default user/passwords `user/user` and `admin/admin` by

```
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/default-users.ldif
Enter LDAP Password:
adding new entry "ou=users,dc=dcm4che,dc=org"
adding new entry "uid=admin,ou=users,dc=dcm4che,dc=org"
adding new entry "uid=user,ou=users,dc=dcm4che,dc=org"
adding new entry "cn=admin,ou=users,dc=dcm4che,dc=org"
adding new entry "cn=user,ou=users,dc=dcm4che,dc=org"
```

2. Since v5.8.0, [realm management permissions are granted](https://github.com/dcm4che/dcm4chee-arc-light/issues/494)
to the `admin` user. For upgrading from previous versions than v5.8.0 one may grant these permissions by

```
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/realm-management.ldif
Enter LDAP Password:
adding new entry "ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=create-client,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=impersonation,ou=realm-management,dc=dcm4che,dc=org"
adding new entry "cn=manage-authorization,ou=realm-management,dc=dcm4che,dc=org"
:
```

3. Since v5.9.0, [role auditlog](https://github.com/dcm4che/dcm4chee-arc-light/issues/534) is assigned
to the `admin` user. For upgrading from previous versions than v5.9.0 one may assign this role by

```
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/auditlog-group-ldif
adding new entry "cn=auditlog,ou=users,dc=dcm4che,dc=org"
```

4. Since v5.13.0, [user permissions are configurable](https://github.com/dcm4che/dcm4chee-arc-light/issues/1206).
For upgrading from previous versions than v5.13.0 one may initiate default permissions by
```
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/init-ui-config.ldif
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/default-ui-permissions.ldif
```

## Wildfly Configuration 

1. Get the latest Java 8, [Wildfly-11.0.0.Final](http://wildfly.org/downloads), [Keycloak-overlay-4.1.0.Final and Keycloak-wildfly-adapter-dist-4.1.0.Final](http://www.keycloak.org/archive/downloads-4.1.0.html)

2. Unzip the keycloak overlay and wildfly adapter zip files into Wildfly directory.

3. Copy configuration files into the WildFly installation:

        > cp -r $DCM4CHEE_ARC/configuration/dcm4chee-arc $WILDFLY_HOME/standalone/configuration [Unix]
        > xcopy %DCM4CHEE_ARC%\configuration\dcm4chee-arc %WILDFLY_HOME%\standalone\configuration\dcm4chee-arc [Windows]
          (Select D = directory)

    *Note*: Beside LDAP Connection configuration `dcm4chee-arc/ldap.properties`, the private key
    `dcm4chee-arc/key.jks` used in TLS connections are not stored in LDAP. _**Ensure that one's LDAP specific values are present in the file `dcm4chee-arc/ldap.properties`.**_

     The Java EE 8 Full Profile configuration can be used as base configuration. To preserve the original WildFly configuration one may copy the original configuration file for JavaEE 8 Full Profile:

           > cd $WILDFLY_HOME/standalone/configuration/
           > cp standalone-full.xml dcm4chee-arc.xml

4. Modify the $WILDFLY_HOME/bin/keycloak-install.cli

           Change
           embed-server --server-config=standalone.xml
           To
           embed-server --server-config=dcm4chee-arc.xml

5. Run the below command from $WILDFLY_HOME/bin to add Keycloak to Wildfly server configuration

            ./jboss-cli.sh --file=keycloak-install.cli [Unix]
            jboss-cli.sh --file=keycloak-install.cli [Windows]

6. In the dcm4chee-arc.xml, in the `keycloak-server` subsystem section add `eventsListener` and its provider, as shown below : 

   For version 5.10.4 or older
            
            ...........
            <subsystem xmlns="urn:jboss:domain:keycloak-server:1.1">
              <web-context>auth</web-context>
                <providers>
                   <provider>
                      module:org.dcm4che.audit-keycloak
                   </provider>
                </providers>
                ............
                <spi name="eventsListener">
                   <provider name="dcm4che-rest" enabled="true">
                       <properties>
                          <property name="includes" value="[&quot;LOGIN&quot;, &quot;LOGIN_ERROR&quot;, &quot;LOGOUT&quot;, &quot;LOGOUT_ERROR&quot;]"/>
                       </properties>
                    </provider>
                 </spi>
                 ...........
            </subsystem>
            ...........

   For version 5.10.5 or newer
   
            ...........
               <subsystem xmlns="urn:jboss:domain:keycloak-server:1.1">
                 <web-context>auth</web-context>
                   <providers>
                      <provider>
                         module:org.dcm4che.audit-keycloak
                      </provider>
                   </providers>
                   ............
                   <spi name="eventsListener">
                      <provider name="dcm4che-audit" enabled="true">
                          <properties>
                             <property name="include-events" value="[&quot;LOGIN&quot;, &quot;LOGIN_ERROR&quot;, &quot;LOGOUT&quot;, &quot;LOGOUT_ERROR&quot;]"/>
                          </properties>
                       </provider>
                    </spi>
                    ...........
               </subsystem>
               ...........

7. If installing version 5.10.5 or newer, then in the Wildfly configuration file, add following system properties just below the list of extensions
  
    ````  
      <system-properties>
          <property name="auth-server-url" value="/auth"/>
          <property name="realm-name" value="dcm4che"/>
          <property name="super-user-role" value="admin"/>
      </system-properties>
    ````
   
   Also, one needs to change the value of `spec-descriptor-property-replacement` 
   
   change
   ````
      <subsystem xmlns="urn:jboss:domain:ee:4.0">
                  <spec-descriptor-property-replacement>false</spec-descriptor-property-replacement>
                  ........
      </subsystem> 
    ````
   to 
   ````
      <subsystem xmlns="urn:jboss:domain:ee:4.0">
                  <spec-descriptor-property-replacement>true</spec-descriptor-property-replacement>
                  ........
      </subsystem>
    ````

8. Either directly use the required binary distribution package or build the dcm4chee-arc-light project (if one has 
cloned the source code) using `-Dsecure=ui` as below (Note : Use `-Dsecure=all` to build secure version of RESTful services as well.)
Optionally one may use `-Ddb=<db>` replacing `<db>` with required database name (eg. oracle, mysql etc). By default postgresql 
version is built. 

    ````
    mvn clean
    mvn install -Dsecure=ui -Ddb=<db>
    ````

9. Update the DCM4CHE dcm4chee-arc-light libraries as JBoss modules (which also contains `keycloak-admin-client` library 
required from version 5.13.1 onwards for [Keycloak token in the forwarded RESTful requests](https://github.com/dcm4che/dcm4chee-arc-light/issues/1364)):

    ````
    > cd  $WILDFLY_HOME
    > unzip $DCM4CHEE_ARC/jboss-modules/dcm4che-jboss-modules-5.x-dcm4chee-arc-light.zip
    ````

10. Start Wildfly 

    ````
    > $WILDFLY_HOME/bin/standalone.sh -c dcm4chee-arc.xml [UNIX]
    > %WILDFLY_HOME%\bin\standalone.bat -c dcm4chee-arc.xml [Windows]
    ````

    and then run the below command to install Keycloak adapter
    
    ````
    > $WILDFLY_HOME/bin/jboss-cli.sh -c --file=adapter-elytron-install.cli [UNIX]
    > %WILDFLY_HOME%\bin\jboss-cli.bat -c --file=adapter-elytron-install.cli [Windows]
    ````
    
11. Login to the keycloak admin at http://localhost:8080/auth and create new Keycloak admin user

    ````
    http://localhost:8080/auth
    User/Password :  admin/admin
    ````

12. Add a new Realm and note down its `Public key` from the `Keys` tab (This will be required in Steps 19 & 20)

            Name : dcm4che
            
13. Create a new Client 'dcm4chee-arc-ui' in 'dcm4che' realm. This configuration will only secure the archive UI.

       - Valid Redirect URI : `/dcm4chee-arc/ui/*`  (For versions 5.10.1 or older)
       - Valid Redirect URI : `/dcm4chee-arc/ui2/*` (For versions 5.10.2 or newer)
       - Admin URL : `/dcm4chee-arc/ui`  (For versions 5.10.1 or older)
       - Admin URL : `/dcm4chee-arc/ui2` (For versions 5.10.2 or newer)
       - Access Type : `Confidential` (For versions 5.10.6 or older. Note down its Secret-Key under the Credentials tab, which will be required in Step 19)
       - Access Type : `Public` (For versions 5.11.0 or newer)
  
           ````
                Client Id : dcm4chee-arc-ui
                Valid Redirect UIs : <Valid Redirect URI>
                Admin URL : <Admin URL>
                Access Type : <Access Type>
           ````

14. For versions 5.10.6 or older, one may create a new Client 'dcm4chee-arc-rs' in 'dcm4che' realm. (Do this step only if 
one needs secured version of RESTful services as well).

    ````
        Client Id : dcm4chee-arc-rs
        Valid Redirect UIs : /dcm4chee-arc/*
        Access Type : Confidential
        Note down its Secret-Key under the Credentials tab (This will be required in Step 20)
    ````

15. Note that this point is an alternative to point 1 in [LDAP Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration#ldap-configuration).                                                      

       - Add a 3 new Roles
    
            ````
                Role name : admin
                Role name : auditlog
                Role name : user
            ````
       - Add a 2 new Users
    
            ````
                Username : user
                Under the Role Mappings tab, map the 'user' role to this newly created user. 
                Under the Credentials tab, set the Password for this user.
            
                Username : admin
                Under the Role Mappings tab, map the 'user', 'auditlog' and 'admin' roles to this newly created user. 
                Under the Credentials tab, set the Password for this user.
            ````

16. In the Events section, under the Config tab in Events Config, add an Event Listener and save it.
    
    For version 5.10.4 or older : _**dcm4che-rest**_  
    For version 5.10.5 or newer : _**dcm4che-audit**_  

17. One may log out, stop the Wildfly and do rest of the Installation steps for Wildfly as given 
[here](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation#setup-wildfly) : Step nos. 4-15

18. Restart Wildfly and deploy secured version of DCM4CHEE archive

            [standalone@localhost:9999 /] deploy $DCM4CHEE_ARC/deploy/dcm4chee-arc-ear-5.x-psql-secure-ui.ear

19. To configure Keycloak settings (done in steps above) in Wildfly configuration for secure UI, replace below the `5.x` with 
the version number that one has built. 
    
    a. Replace also `Public-Key` and `Secret-Key` with values from steps 12 and 13 respectively.
    
    - For versions 5.10.1 or older
    ````
    /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,realm-public-key=Public-Key,auth-server-url=/auth)
    /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui-5.x-secure.war/credential=secret:add(value=Secret-Key)
    ````
    - For versions 5.10.2 or newer
    ```` 
    /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,realm-public-key=Public-Key,auth-server-url=/auth)
    /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x-secure.war/credential=secret:add(value=Secret-Key)
    ````
    b. For versions 5.11.0 or newer 
    ````
    /subsystem=keycloak/secure-deployment=dcm4chee-arc-ui2-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-ui,auth-server-url=/auth,ssl-required=external,public-client=true)
    ````    
     
20. To configure Keycloak settings (done in steps above) in Wildfly configuration for secure 
RESTful services, replace below the `5.x` with the version number that one has built. 

    a. For version 5.10.6 or older, replace also `<Public-Key>` and `<Secret-Key>` with values from steps 12 and 14 respectively.
    
        /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-rs,realm-public-key=<Public-Key>,auth-server-url=/auth)
        /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x-secure.war/credential=secret:add(value=<Secret-Key>)

    b. For versions 5.11.0 or newer
    
        /subsystem=keycloak/secure-deployment=dcm4chee-arc-war-5.x-secure.war/:add(realm=dcm4che,resource=dcm4chee-arc-rs,auth-server-url=/auth,ssl-required=external,bearer-only=true)
        
21. Access Keycloak user login page to start using secured archive.

    - For versions 5.10.1 or older
 
        http://localhost:8080/dcm4chee-arc/ui

    - For versions 5.10.2 or newer

        http://localhost:8080/dcm4chee-arc/ui2


Keycloak User Storage Federation
--------------------------------
This should be followed only if point 1 was followed in the [LDAP Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration#ldap-configuration) section.

1. Login to Keycloak admin console - http://localhost:8080/auth/. 
In the _**Dcm4che**_ realm go to _**User Federation**_, then go to _**Add Provider**_ and select _**ldap**_

2. On the following screen that comes up, in the _**Edit Mode**_ dropdown select _**WRITABLE**_

3. _**Sync registrations**_ turn _**ON**_

4. In the _**Vendor dropdown**_ select _**Other**_. Once this is done, most of the mandatory fields are pre-populated, which need to be kept as it is.

5. In the _**Connection URL**_ field, enter _**ldap://localhost:389**_

6. In the _**Users DN**_ field, enter _**ou=users,dc=dcm4che,dc=org**_. One may now go to _**Test connection**_ and see that it is successful or not.

7. In the _**Bind DN**_, enter _**cn=admin,dc=dcm4che,dc=org**_.
In _**Bind Credential**_ enter the password one has set for this connection. One can get these values also from properties of one's connection in LDAP. Use _**Test authentication**_ to check if it is successful or not.

8. _**Save**_ it. One can now see the newly created provider id on top of the page. Go to the _**Mappers**_ tab and select _**Create**_.

9. In the _**Mapper type**_, select _**role-ldap-mapper**_. In the _**Name**_ field, enter _**role**_.

10. In the _**LDAP Roles DN**_ field, enter _**ou=users,dc=dcm4che,dc=org**_ and `Save`.

11. Go back to the created User Federation and select _**Synchronize all users**_. One should see a success message. One can also verify the _**Roles**_ : _**admin, auditlog**_ and _**user**_. Verify Users : _**admin**_ and _**user**_