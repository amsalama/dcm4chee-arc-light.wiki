### Creation of Keystore.jks

The below tool is used to generate a new keystore.jks file with the key algorithm as RSA
````
keytool -genkeypair -keyalg RSA -keystore keystore.jks
````
Once the above command is typed, it will prompt for details to be entered by user as shown below
````
Enter keystore password:
Re-enter new password:
What is your first and last name?
  [Unknown]:
What is the name of your organizational unit?
  [Unknown]:
What is the name of your organization?
  [Unknown]:  dcm4che
What is the name of your City or Locality?
  [Unknown]:  Vienna
What is the name of your State or Province?
  [Unknown]:  Vienna
What is the two-letter country code for this unit?
  [Unknown]:  AT
Is CN=Unknown, OU=Unknown, O=dcm4che, L=Vienna, ST=Vienna, C=AT correct?
  [no]:  yes

Enter key password for <mykey>
        (RETURN if same as keystore password):
Re-enter new password:
````

The password entered above will be needed in LDAP configuration mentioned below.


### LDAP Configuration for TLS Handshake tests

1. Place this newly created keystore.jks file in your jboss location : /wildfly-9.0.2.Final/standalone/configuration/dcm4chee-arc/keystore.jks   
2. On device level, add the attribute dcmKeystoreURL and its value should point the above location.
3. On device level, add another attribute dcmKeystorePin. The value should be the password used while generating the keystore.jks as shown above in __Creation of keystore.jks__