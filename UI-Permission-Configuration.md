## Control Who Sees What
With version 5.13.0 of dcm4chee-arc-light (Secured Version), we have built the possibility to control the visibility of some parts of the UI. If you don't want or don't need permission configuration, you can define some [super-user-role](https://github.com/dcm4che-dockerfiles/dcm4chee-arc-psql#super_user_role) and add that role to the user(s) in the Keycloak for the user that will use the UI.

## Permission Configuration
### Where to find the Permission Configuration in the UI
1. Go to `Menu -> Configuration`, then on Devices page, use Edit Device of `dcm4chee-arc` device.
2. Go to `Extensions` and Edit Extension of `Device Extension`, open the `Child Objects` block and click the (first) element (by default called `default`) on the drop-down of the `UI Configuration`, open `Child Objects` and there you can find the `Permission` part.
### Editing Permissions
If you edit/add some permission in the UI Configurator, you will see  4 attributes, `UI Permission Name`, `UI Action`, `UI Action Parameter` and `Accepted User Role`.

The combination of `UI Action` and `UI Action Parameter` is defining the part (Element, Block, Menu etc) in the UI, where the permission should apply, the `Accepted User Role` attribute is defining the user roles that the combination (`UI Action` and `UI Action Parameter`) is active. `UI Permission Name` is only some name that you can change as you wish. 

Here you can see a list of all combinations that are possible and can be used:

**In Open Source Version:**
<table>
<tr>
    <th>UI Action Value</th>
    <th>Valid UI Action Parameter Value</th>
    <th>Meaning</th>
    <th>Current UI Permission Name</th>
  </tr>
<tr>
    <td rowspan="2"><i>menu-studies</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Studies</b></td>
    <td>Menu - Studies</td>
</tr>
<tr>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility  of the Menu Point <b>Studies</b></td>
    <td>Menu - Studies</td>
</tr>
<tr>
    <td><i>action-studies-more_function</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>More Functions</i> drop-down in the <b>Studies</b> page</td>
    <td>Action - Studies - More Function</td>
</tr>
<tr>
    <td><i>action-studies-viewer</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Open Viewer</i> Icon/Button</td>
    <td>Action - Studies - Open Viewer</td>
</tr>
<tr>
    <td><i>action-studies-study</i></td>
    <td><i>edit</i></td>
    <td>Controls the Visibility of <i>Edit</i> Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Edit study</td>
</tr>
<tr>
    <td><i>action-studies-study</i></td>
    <td><i>upload</i></td>
    <td>Controls the Visibility of <i>Upload</i>-Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Upload File in study</td>
</tr>
<tr>
    <td><i>action-studies-verify_storage_commitment</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Verify Storage Commitment</i>-Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Verify Storage Commitment</td>
</tr>
<tr>
    <td><i>action-studies-download</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Download</i>-Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Delete study</td>
</tr>
<tr>
    <td><i>action-studies-restore_study</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Restore Studie</i>-Button in the <b>Studies</b> page</td>
    <td>Action - Studies - Restore Study</td>
</tr>
<tr>
    <td><i>action-studies-copy_merge_move</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of Copy-Merge-Move-Block of Buttons in the <b>Studies</b> page</td>
    <td>Action - Studies - Copy Merge Move</td>
</tr>
<tr>
    <td><i>action-studies-patient</i></td>
    <td><i>edit</i></td>
    <td>Controls the Visibility of <i>Edit</i>-Button for the Patients in the <b>Studies</b> page</td>
    <td>Action - Studies - Edit Patient</td>
</tr>
<tr>
    <td><i>action-studies-mwl</i></td>
    <td><i>create</i></td>
    <td>Controls the Visibility of <i>Create</i>-Button for the MWL in the <b>Studies</b> page</td>
    <td>Action - Studies - Create MWL</td>
</tr>
<tr>
    <td><i>action-studies-patient</i></td>
    <td><i>delete</i></td>
    <td>Controls the Visibility of <i>Delete</i>-Button for the Patient in the <b>Studies</b> page</td>
    <td>Action - Studies - Delete Patient</td>
</tr>
<tr>
    <td><i>action-studies-study</i></td>
    <td><i>export</i></td>
    <td>Controls the Visibility of <i>Export</i>-Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Export study</td>
</tr>
<tr>
    <td><i>action-studies-study</i></td>
    <td><i>reject</i></td>
    <td>Controls the Visibility of <i>Reject</i>-Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Reject study</td>
</tr>
<tr>
    <td><i>action-studies-study</i></td>
    <td><i>restore</i></td>
    <td>Controls the Visibility of <i>Restore</i>-Button for the Studies in the <b>Studies</b> page</td>
    <td>Action - Studies - Restore study</td>
</tr>
<tr>
    <td><i>action-studies-serie</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Show Series</i>-Button in the <b>Studies</b> page</td>
    <td>Action - Studies - Show Series</td>
</tr>
<tr>
    <td><i>action-studies-serie</i></td>
    <td><i>export</i></td>
    <td>Controls the Visibility of <i>Export</i>-Button for the Series in the <b>Studies</b> page</td>
    <td>Action - Studies - Export Series</td>
</tr>
<tr>
    <td><i>action-studies-serie</i></td>
    <td><i>reject</i></td>
    <td>Controls the Visibility of <i>Reject</i>-Button for the Series in the <b>Studies</b> page</td>
    <td>Action - Studies - Reject Series</td>
</tr>
<tr>
    <td><i>action-studies-serie</i></td>
    <td><i>restore</i></td>
    <td>Controls the Visibility of <i>Restore</i>-Button for the Series in the <b>Studies</b> page</td>
    <td>Action - Studies - Restore Series</td>
</tr>
<tr>
    <td><i>action-studies-instance</i></td>
    <td><i>export</i></td>
    <td>Controls the Visibility of <i>Export</i>-Button for the Instances in the <b>Studies</b> page</td>
    <td>Action - Studies - Export Instance</td>
</tr>
<tr>
    <td><i>action-studies-serie</i></td>
    <td><i>reject</i></td>
    <td>Controls the Visibility of <i>Reject</i>-Button for the Instances in the <b>Studies</b> page</td>
    <td>Action - Studies - Reject Instance</td>
</tr>
<tr>
    <td><i>action-studies-instance</i></td>
    <td><i>restore</i></td>
    <td>Controls the Visibility of <i>Restore</i>-Button for the Instances in the <b>Studies</b> page</td>
    <td>Action - Studies - Restore Instance</td>
</tr>
<tr>
    <td><i>action-studies-mwl</i></td>
    <td><i>upload</i></td>
    <td>Controls the Visibility of <i>Upload</i>-Button for the MWL in the <b>Studies</b> page</td>
    <td>Action - Studies - Edit MWL</td>
</tr>
<tr>
    <td><i>action-studies-mwl</i></td>
    <td><i>delete</i></td>
    <td>Controls the Visibility of <i>Delete</i>-Button for the MWL in the <b>Studies</b> page</td>
    <td>Action - Studies - Delete MWL</td>
</tr>
<tr>
    <td><i>action-studies-count</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Count</i>-Button in the <b>Studies</b> page</td>
    <td>Action - Studies - Count</td>
</tr>
<tr>
    <td><i>action-studies-size</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of <i>Size</i>-Button in the <b>Studies</b> page</td>
    <td>Action - Studies - Size</td>
</tr>

<tr>
    <td><i>menu-configuration</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Configuraiton</b></td>
    <td>Menu - Configuration</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-configuration->devices</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Devices</b> in <b>Configuration</b> page</td>
    <td>Tab - Configuration Devices</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visible of the Tab <b>Devices</b> in <b>Configuration</b> page</td>
    <td>Tab - Configuration Devices</td>
</tr>

<tr>
    <td><i>action-devicelist-device_configuration</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Permission to configure a device</td>
    <td>Action - Device Configuration</td>
</tr>

<tr>
    <td rowspan="2"><i>tab-configuration->ae_list</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Ae List</b> in <b>Configuration</b> page</td>
    <td>Tab - Configuration Ae List</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Ae List</b> in <b>Configuration</b> page</td>
    <td>Tab - Configuration Ae List</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-configuration->hl7_applications</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Hl7 Applications</b> in <b>Configuration</b> page</td>
    <td>Tab - Configuration Hl7 Applications</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Hl7 Applications</b> in <b>Configuration</b> page</td>
    <td>Tab - Configuration Hl7 Applications</td>
</tr>
<tr>
    <td><i>action-devicelist-device_configuration</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Buttons that has to do with editing devices in <b>Devicelist</b> page</td>
    <td>Action - Device Config Actions</td>
</tr>

<tr>
    <td><i>menu-monitoring</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Monitoring</b></td>
    <td>Menu - Monitoring</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-monitoring->associations</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Associations</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Associations</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Associations</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Associations</td>
</tr>

<tr>
    <td rowspan="2"><i>tab-monitoring->queues</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Queues</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Queues</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Queues</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Queues</td>
</tr>

<tr>
    <td rowspan="2"><i>tab-monitoring->control</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Control</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Control</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Control</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Control</td>
</tr>

<tr>
    <td rowspan="2"><i>tab-monitoring->export</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Export</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Export</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Accessibility of the Tab <b>Export</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Export</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-monitoring->external_retrieve</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>External Retrieve</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring External Retrieve</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>External Retrieve</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring External Retrieve</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-monitoring->storage_commitments</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Storage Commitments</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Storage Commitments</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Storage Commitments</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Storage Commitments</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-monitoring->storage_systems</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Storage Systems</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Storage Systems</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Storage Systems</b> in <b>Monitoring</b> page</td>
    <td>Tab - Monitoring Storage Systems</td>
</tr>

<tr>
    <td><i>action-monitoring->queues-all_action</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the <i>More Function</i>-Block in the Monitoring-><b>Queues</b> page</td>
    <td>Action - Monitoring Queues All Actions</td>
</tr>
<tr>
    <td><i>action-monitoring->queues-single_action</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Action-Buttons (e.g. Cancel,Reschedule,Delete) in the Monitoring-><b>Queues</b> page</td>
    <td>Action - Monitoring Queues Single Actions</td>
</tr>
<tr>
    <td><i>action-monitoring->export-all_action</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Action-Block (Download-CSV and All Actions) in the Monitoring-><b>Export</b> page</td>
    <td>Action - Monitoring Export All Actions</td>
</tr>
<tr>
    <td><i>action-monitoring->export-single_action</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Action-Buttons (e.g. Cancel,Reschedule,Delete) in the Monitoring-><b>Export</b> page</td>
    <td>Action - Monitoring Export Single Action</td>
</tr>
<tr>
    <td><i>action-monitoring->external_retrieve-all_action</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Action-Block (Download-CSV, Upload-CSV and All Actions) in the Monitoring-><b>External retrieve</b> page</td>
    <td>Action - Monitoring - External Retrieve All Actions</td>
</tr>
<tr>
    <td><i>action-monitoring->external_retrieve-single_action</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Action-Buttons (e.g. Cancel,Reschedule,Delete) in the Monitoring-><b>External Retrieve</b> page</td>
    <td>Action - Monitoring - External Retrieve Single Action</td>
</tr>
</table>

[**In Pro Version:**](http://web.j4care.com/dcm4chepro)<table>
<tr>
    <th>UI Action Value</th>
    <th>Valid UI Action Parameter Value</th>
    <th>Meaning</th>
    <th>Current UI Permission Name</th>
  </tr>
<tr>
    <td rowspan="2"><i>menu-lifecycle_management</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Lifecycle Management</b></td>
    <td>Menu - Lifecycle Management</td>
</tr>
<tr>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Menu Point <b>Lifecycle Management</b></td>
    <td>Menu - Lifecycle Management</td>
</tr>

<tr>
    <td rowspan="2"><i>menu-audit_record_repository</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Audit Record Repository</b></td>
    <td>Menu - Audit Record Repository</td>
</tr>
<tr>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Menu Point <b>Audit Record Repository</b></td>
    <td>Menu - Audit Record Repository</td>
</tr>

<tr>
    <td><i>menu-correct_data</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Correct Data</b></td>
    <td>Menu - Correct Data</td>
</tr>
<tr>
    <td><i>menu-move_data</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Move Data</b></td>
    <td>Menu - Move Data</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-move_data->retrieve</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Retrieve</b> in <b>Move Data</b> page</td>
    <td>Tab - Move Data Retrieve</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Retrieve</b> in <b>Move Data</b> page</td>
    <td>Tab - Move Data Retrieve</td>
</tr>
<tr>
    <td><i>menu-statistics</i></td>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Statistics</b></td>
    <td>Menu - Statistics</td>
</tr>
<tr>
    <td rowspan="2"><i>menu-dashboard</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Menu Point <b>Dashboard</b></td>
    <td>Menu - dashboard</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Menu Point <b>Dashboard</b></td>
    <td>Menu - dashboard</td>
</tr>

<tr>
    <td rowspan="2"><i>tab-move_data->export</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Export</b> in <b>Move Data</b> page</td>
    <td>Tab - Move Data Export</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visible of the Tab <b>Export</b> in <b>Move Data</b> page</td>
    <td>Tab - Move Data Export</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-statistics->statistics</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Statistics</b> in <b>Statistics</b> page</td>
    <td>Tab - Statistics</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visible of the Tab <b>Statistics</b> in <b>Statistics</b> page</td>
    <td>Tab - Statistics</td>
</tr>
<tr>
    <td rowspan="2"><i>tab-statistics->studies-stored</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Studies Stored</b> in <b>Statistics</b> page</td>
    <td>Tab - Statistics Studies Stored</td>
</tr>
<tr>
    <td><i>visible</i></td>
    <td>Controls the Visibility of the Tab <b>Studies Stored</b> in <b>Statistics</b> page</td>
    <td>Tab - Statistics Studies Stored</td>
</tr>
<tr>
    <td><i>tab-correct_data->diff</i></td>
    <td><i>accessible</i></td>
    <td>Controls the Accessibility of the Tab <b>Diff</b> in <b>Correct Data</b> page</td>
    <td>Tab - Correct Data Diff</td>
</tr>
</table>