# 5200_final_project
This is a repository for clairegl's BMIN 5200 Final Project. This repo contains, the file for an expert system developled using CLIPS.

## Paper Abstract 
The triaging and rooming of patients requires consistent decision making to ensure that patients are appropriately prioritized. CYTS is an expert system created for Clinic Y, an employer sponsored health center. The goal of the system is to aid Hosts, those in charge of patient rooming, through the patient triaging workflow. The system incorporates patient and appointment information, as well as patient symptoms to guide Hosts through determining appropriate next steps. Development included addressing challenges on workflow state tracking and patient and appointment representation. The resulting system serves as a minimum viable product (MVP) that demonstrates base functionality of a system to support Host workflow.

## Scenario Based Validation
The following scenarios were used to validate the expert system. Each scenario represents a specific decision or interaction between rules.
|ID|Scenario|Conditions|Expected Outcome|Passed|
|---|---|---|---|---|
|1|Scheduled VIP patient|Existing patient, VIP = yes, has_visit = yes|High, room immediately|yes|
|2|Walk-in VIP patient|Existing patient, VIP = yes, has_visit = no |High, room immediately|yes|
|3|Patient with visible bleeding |Existing patient, VIP = no, is_bleeding = yes|High, room immediately|yes|
|4|Patient with chest pain|Existing patient, VIP = no, chest_pain = yes|High, room immediately|yes|
|5|Patient with visible distress|Existing patient, VIP = no, is_distressed = yes|High, room immediately|yes|
|6|Patient with multiple high-priority symptoms|Existing patient, VIP = no, is_bleeding = yes, chest_pain = yes, is_distressed = yes|High, room immediately|yes|
|7|Scheduled PCP patient|Existing patient, VIP = no, has_visit = yes, pcp = yes, early = no|low, room in order of arrival|yes|
|8|Early or late scheduled PCP appointment |Existing patient, VIP = no, has_visit = yes, pcp = yes, early = yes|low, contact provider|yes|
|9|Scheduled therapy patient|Existing patient, VIP = no, has_visit = yes, therapy = yes, early = no|low, contract provider|yes|
|10|Scheduled opto patient|Existing patient, VIP = no, has_visit = yes, opto = yes, early = no|low, contract provider|yes|
|11|Walk-in opto patient with health event and no available appointments|Existing patient, has_visit = no, opto = yes, health_event = yes, appt_avaliable = no|medium, contact provider|yes|
|12|Walk-in PCP patient with health event and no available appointments|Existing patient, has_visit = no,  PCP = yes, health_event = yes, appt_avaliable = no|medium, contact provider|yes|
|13|Walk-in PCP patient with health event and available appointments|Existing patient, has_visit = no,  PCP = yes, health_event = yes, appt_avaliable = yes|medium, schedule patient for today|yes|
|14|Walk-in PCP patient with no health event and available appointments|Existing patient, has_visit = no,  PCP = yes, health_event = no, appt_avaliable = yes|low, schedule patient for future date|yes|
|15|Patient not register in system|Not an existing patient|n/a, contact clinic manager|yes|
