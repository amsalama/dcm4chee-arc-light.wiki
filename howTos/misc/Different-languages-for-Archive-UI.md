## Overview

This page briefly describes how one can internationalize archive UI in a language other than English. The whole text 
content of archive UI is broadly divided in two parts : 
- Text for UI different components and pages
- Configuration schemas used to configure various entities in the archive

Refer [Resources for providing different languages for the Web UI of dcm4chee-arc-light](https://github.com/dcm4che/dcm4chee-arc-lang#resources-for-providing-different-languages-for-the-web-ui-of-dcm4chee-arc-light) 
to provide changes in your specific language for both the parts.

Currently, the archive UI can be configured in a different language only for the secured version of archive. Supporting 
it for the unsecured version of archive is [not implemented yet](https://github.com/dcm4che/dcm4chee-arc-light/issues/2293).

Apart from the language specific changes that you do in [dcm4chee-arc-lang](https://github.com/dcm4che/dcm4chee-arc-lang), 
you still have to open an issue in [dcm4chee-arc-light](https://github.com/dcm4che/dcm4chee-arc-light) to support your 
language code in the list of languages in a specific file in UI code, as the [language codes list is hardcoded](https://github.com/dcm4che/dcm4chee-arc-light/blob/master/dcm4chee-arc-ui2/src/app/constants/globalvar.ts#L320).
 