## Control Who Sees What
With version 5.13.0 of dcm4chee-arc-light (Secured Version) we have build the possibility to control the visibility of some parts of the UI. If you don't want or need permission configuration, you can define some [super-user-role](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#super_user_role).

## Permission Configuration
You have two possibilities to add/change the permissions for the UI, Archive UI and LDAP.

## Using Archive UI
1. Go to `Menu -> Configuration`, then on Devices page, use Edit Device of `dcm4chee-arc` device.
2. Go to `Extensions` and Edit Extension of `Device Extension`, open the `Child Objects` block and click the first element (by default called `default`) on the drop-down of the `UI Configuration`
3. If you open `Child Objects` you can see the `Permission` child.
