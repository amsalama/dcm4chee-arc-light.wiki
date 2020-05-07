- [Secure Archive with Keycloak](Secure-Archive-UI-and-RESTful-Services-using-Keycloak) and [add Google's certificate CA 
to Keycloak's Truststore](#add-googles-certificate-ca-to-keycloaks-truststore). Create 
[Google as Identity Provider](https://www.keycloak.org/docs/latest/server_admin/#google) in `dcm4che` realm. 
- Please follow the steps exactly as mentioned in the link above. The only difference is that you create 
the identity provider in `dcm4che` realm instead of `master` realm. Except for `Client ID` and `Client Secret`, that one 
gets from Google, remaining field values are unchanged and set to defaults.

## Add Google's certificate CA to Keycloak's Truststore

- Go to Google's website and download the PEM certificate from `View Page Info -> Security -> View Certificate -> Global Sign`.
- Add this to Keycloak's truststore present in your standalone Keycloak server's location at 
`$KEYCLOAK_HOME/standalone/configuration/keystores/cacerts.jks` using `keytool`
    ````
    keytool -import -alias google -file ~/Downloads/www-google-com.pem -storetype JKS -keystore cacerts.jks
    ````
  Replace `~/Downloads/www-google-com.pem` with the location where you have the Google certificate downloaded.
- Restart Keycloak server.

## Mapper Configuration

1. Once you have added your project in Google and added an identity provider in `dcm4che` realm in your Keycloak, you will
need to create `Mapper(s)` to assign roles to the users, authenticating themselves via Google, to be able to access and/or 
have modification rights on the archive. Go to the `Mappers` tab and click `Create`. 
2. Select `Hardcoded Role` from `Mapper Type` dropdown. 
3. For the `Role` field `Select Role` as `user`. Enter `Name` for your mapper and `Save`.
4. If you want users authenticated via Google to also have admin rights, create a second mapper and repeat steps 2 and 3,
except `Select Role` as `admin`. 

## Verification

Once the above configurations are done correctly, you will see `Google` button on the archive's login page. Login via Google 
to see the archive UI page. 

- Note that, if the user did not have the First/Last name fields set in his/her profile in Google, the `Update Profile` page is 
seen when he/she authenticates with the user/password. This page shows the fields `Username`, `Email`, `First Name`, and `Last Name`.
Once the fields are updated, user can proceed to see the archive UI page. 
- This is because by default when you created the Identity Provider, the `First Login Flow` is set as `first broker login`. 
- If one wants to skip the `Update Profile` page shown to the user when he/she logs in, one may do so by going to 
`Authentication` in `dcm4che` realm. Select `First Broker Login`. The `Review Profile` is `Required`. Go to `Actions`, 
select `Config`. Default value for `Update Profile on First Login` is `missing`. Change it to `off` and `Save`.


