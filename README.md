# Brute-Force Detector

A Bash script that reads SSH logs and flags IPs with repeated failed logins.

## Usage
    sudo ./detector.sh        # alert at 3 failures
    sudo ./detector.sh 5      # alert at 5 failures

## Tested on
Kali Linux, using failed logins I generated against my own machine.
