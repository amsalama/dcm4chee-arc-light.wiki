Upgrade [Database](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade#update-database-schema), 
and [LDAP](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade#update-ldap-schema).
In addition to upgrading [Wildfly](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Upgrade#update-wildfly-deployment) 
below upgrade also needs to be done for secured archive.

## LDAP Configuration

- Version 5.6.0 onwards, one may directly import the _**default-users.ldif**_ file into LDAP. This file consists of 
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

- Since v5.8.0, [realm management permissions are granted](https://github.com/dcm4che/dcm4chee-arc-light/issues/494)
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

- Since v5.9.0, [role auditlog](https://github.com/dcm4che/dcm4chee-arc-light/issues/534) is assigned
to the `admin` user. For upgrading from previous versions than v5.9.0 one may assign this role by

```
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/auditlog-group-ldif
adding new entry "cn=auditlog,ou=users,dc=dcm4che,dc=org"
```

- Since v5.13.0, [user permissions are configurable](https://github.com/dcm4che/dcm4chee-arc-light/issues/1206).
For upgrading from previous versions than v5.13.0 one may initiate default permissions by
```
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/init-ui-config.ldif
> $ ldapadd -xW -Dcn=admin,dc=dcm4che,dc=org -f $DCM4CHEE_ARC/ldap/default-ui-permissions.ldif
```

## Wildfly Configuration

1. Before you can start accessing the secured archive, change the version numbers in the names of secure-deployments 
in the keycloak subsystem in the wildfly configuration file as shown below : (Replace `5.x.old` and `5.x.new` with required version numbers)

   - If upgrading to version 5.10.2 or newer : 


         <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui2-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.old-secure.war">
                ......
            </secure-deployment>
        </subsystem>
        
   To

         <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui2-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.new-secure.war">
                ......
            </secure-deployment>
        </subsystem>

        
   - If upgrading to version 5.10.1 or older :         


         <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.old-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.old-secure.war">
                ......
            </secure-deployment>
        </subsystem>

   To
       
        <subsystem xmlns="urn:jboss:domain:keycloak:1.1">
            <secure-deployment name="dcm4chee-arc-ui-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arc-war-5.x.new-secure.war">
                ......
            </secure-deployment>
            <secure-deployment name="dcm4chee-arr-proxy-5.x.new-secure.war">
                ......
            </secure-deployment>
        </subsystem>
        
Note that one may have just one or more war file names as specified here. 
- It depends on one's application if one had secured only UI or RESTful services as well. Refer points 13-14 in [Installation & Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration).
- Also one may or may not have enabled [Authentication & Logging HTTP proxy to Kibana](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Authentication-and-logging-HTTP-proxy-to-Kibana).

2. If upgrading to version 5.10.5 or newer, then in the Wildfly configuration file, add following system properties just 
below the list of extensions


        <system-properties>
            <property name="auth-server-url" value="/auth"/>
            <property name="realm-name" value="dcm4che"/>
        </system-properties>
        
  - Also, one needs to change the value of `spec-descriptor-property-replacement` 
      
   change  
    
         <subsystem xmlns="urn:jboss:domain:ee:4.0">
                     <spec-descriptor-property-replacement>false</spec-descriptor-property-replacement>
                     ........
         </subsystem> 

   to 
  
         <subsystem xmlns="urn:jboss:domain:ee:4.0">
                     <spec-descriptor-property-replacement>true</spec-descriptor-property-replacement>
                     ........
         </subsystem>

  - Also, `eventsListener` and its `provider` needs to be changed in the `keycloak-server` subsystem section.
  
   change
   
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
   
   to
   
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

3. If upgrading to version 5.13.0 or newer, then in the Wildfly configuration file, add following system property just 
below the list of extensions. (Note that you have `admin` role configured in Keycloak as per point 15/16 in [Installation and Configuration](https://github.com/dcm4che/dcm4chee-arc-light/wiki/Installation-and-Configuration))


        <system-properties>
            .......
            .......
            <property name="super-user-role" value="admin"/>
        </system-properties>
        
4. If upgrading  to version 5.13.1 or newer, install `keycloak-admin-client` library as JBoss modules (required for 
[Keycloak token in the forwarded RESTful requests](https://github.com/dcm4che/dcm4chee-arc-light/issues/1364)). 
_**Replace `5.x.x` with correct version number.**_

        > cd  $WILDFLY_HOME
        > unzip $DCM4CHEE_ARC/jboss-modules/dcm4che-jboss-modules-5.x.x.zip

Restart wildfly and access secured archive UI.