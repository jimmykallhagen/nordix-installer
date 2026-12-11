#!/bin/bash
# Greeter user setup

# chose a system UID (under 1000) - so the greeter user not chows up in the display manager som login options
GREETER_UID=999

# create the greeter user with a id under 1000
useradd -r -u ${GREETER_UID} -s /usr/sbin/nologin greeter

# add the groups to the greeter user
usermod -aG video,audio,input greeter
