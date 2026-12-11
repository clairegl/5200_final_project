;; INITAL SET UP

(deftemplate active_patient ;captures information about the pateint being actively triaged

	; PT INFO
	(slot patient_id (type INTEGER))
	(slot patient_name (type STRING))
	(slot patient_dob  (type STRING))
	(slot patient_vip (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot has_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot is_early (type SYMBOL)
		(allowed-symbols yes no unknown))
	
	; PT SYMPTOMS
	(slot is_bleeding (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot chest_pain (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot is_distressed (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot health_event (type SYMBOL)
		(allowed-symbols yes no unknown))
	
)

(deftemplate patient ;captures patients in the Clinic Y system

	; PT INFO
	(slot patient_id (type INTEGER))
	(slot patient_name (type STRING))
	(slot patient_dob  (type STRING))
	(slot patient_vip (type SYMBOL)
		(allowed-symbols yes no unknown))	
)

(deftemplate triage ;captures triage priority of an indivudal patient
	(slot triage_priority (type SYMBOL)
		(allowed-symbols high medium low unknown))
	(slot triage_action (type STRING))
)

; Triage status inspried by Stop and Go and Take a Walk examples on page 29
; https://www.clipsrules.net/documentation/v631/ug631.pdf
(deftemplate collect_triage ;captures status in the triage workflow
	(slot status (type SYMBOL)
		(allowed-symbols start lookup high chk_high schedule chk_sch no_appt yes_appt done))
)

(deftemplate visit_information ;captures information about a schdueled visit
	(slot visit_id (type INTEGER))
	(slot patient_id (type INTEGER))
	(slot visit_time (type INTEGER))
	(slot opto_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot therapy_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot pcp_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
)

(deftemplate active_visit ;captures visit information related to the active patient
	(slot visit_id (type INTEGER))
	(slot patient_id (type INTEGER))
	(slot visit_time (type INTEGER))
	(slot opto_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot therapy_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
	(slot pcp_visit (type SYMBOL)
		(allowed-symbols yes no unknown))
)

(deftemplate appt_avaliable ;captures information about the current scheudle
	(slot open_appt (type SYMBOL)
		(allowed-symbols yes no unknown))
)

;;--------------------------------------
;; ASSERT SCHEDULED PATIENTS (FACTS)

(deffacts database
	(patient
		(patient_id 1)
      (patient_name "Lando Norris")
      (patient_dob "11/13/1999")
      (patient_vip yes)
	)
	
	(patient
		(patient_id 2)
      (patient_name "Lewis Hamilton")
      (patient_dob "01/07/1985")
      (patient_vip no)
	)
	
	(patient
		(patient_id 3)
      (patient_name "Max Verstappen")
      (patient_dob "09/30/1997")
      (patient_vip yes)
	)
	(visit_information 
		(visit_id 1)
		(patient_id 3)
		(visit_time 1030)
		(opto_visit no)
		(therapy_visit yes)
		(pcp_visit no)
	)
	
	(patient
		(patient_id 4)
      (patient_name "Alex Albon")
      (patient_dob "03/23/1996")
      (patient_vip no)
	)
	(visit_information 
		(visit_id 2)
		(patient_id 4)
		(visit_time 900)
		(opto_visit no)
		(therapy_visit yes)
		(pcp_visit no)
	)
	
	(patient
		(patient_id 5)
      (patient_name "Oliver Bearman")
      (patient_dob "05/08/2005")
      (patient_vip no)
	)
	
	(patient
		(patient_id 6)
      (patient_name "Isack Hadjar")
      (patient_dob "07/28/2004")
      (patient_vip no)
	)
	(visit_information 
		(visit_id 3)
		(patient_id 6)
		(visit_time 1530)
		(opto_visit no)
		(therapy_visit no)
		(pcp_visit yes)
	)
	
	(patient
		(patient_id 7)
      (patient_name "George Russell")
      (patient_dob "02/15/1998")
      (patient_vip no)
	)
	(visit_information 
		(visit_id 4)
		(patient_id 7)
		(visit_time 900)
		(opto_visit yes)
		(therapy_visit no)
		(pcp_visit no)
	)
)

;;--------------------------------------

;; COLLECT PATIENT INFORMATION
(deffacts initialize_workflow

 	(active_patient
 		(patient_id 0)
      (patient_name "unknown")
      (patient_dob "unknown")
      (patient_vip unknown)
      (has_visit unknown)
      (is_early unknown)
      (is_bleeding unknown)
      (chest_pain unknown)
      (is_distressed unknown)
      (health_event unknown)
   )
    
   (active_visit
		(visit_id 0)
		(patient_id 0)
		(visit_time 0000)
		(opto_visit unknown)
		(therapy_visit unknown)
		(pcp_visit unknown)
	)
	
	(triage
		(triage_priority unknown)
		(triage_action "unknown")
	)
	
	(collect_triage
		(status start)
	)

	(appt_avaliable
		(open_appt unknown)
	)
)

(defrule collect_pt_info ;collects information to identify the patient
	
	?s <- (collect_triage (status start))
	?p <- (active_patient)
	
	=>
	
	(printout t "Enter patient name: ")
   	(bind ?name (readline))
   (printout t "Enter patient date of birth: ")
   	(bind ?dob (readline))
   
 	(modify ?p
        (patient_name ?name)
        (patient_dob ?dob)
   )
   (modify ?s (status lookup))
)

;;--------------------------------------
;; RETURN PT INFORMATION DATABASE

(defrule pt_exisits ;determines if the patient exisits in the scheudle
	?s <- (collect_triage (status lookup))
	
	?l <- (active_patient (patient_name ?name)
								 (patient_dob ?dob)
			)
			
	?p <- (patient (patient_id ?pid)
						(patient_name ?name)
						(patient_dob ?dob)
						(patient_vip ?vip)
			)
	?v <- (visit_information (visit_id ?vid)
									 (patient_id ?pid)
									 (visit_time ?time)
									 (opto_visit ?opto)
									 (therapy_visit ?therapy)
									 (pcp_visit ?pcp)
			)
	?a <- (active_visit)
	
	=>
	(printout t "--------" crlf)
	(printout t "This patient has a visit." crlf)
	(printout t "Name: " ?name crlf)
	(printout t "DOB: " ?dob crlf)
	(printout t "VIP? " ?vip crlf)
	(printout t "Appointment Time: " ?time crlf)
	(printout t "Optometry Visit?: " ?opto crlf)
	(printout t "Therapy Visit?: " ?therapy crlf)
	(printout t "Primary Care Visit?: " ?pcp crlf)
	(printout t "--------" crlf)
	
	(modify ?l (patient_id ?pid)
				  (patient_vip ?vip)
				  (has_visit yes))
				  
	(modify ?a (visit_id ?vid)
				  (patient_id ?pid)
								(visit_time ?time)
								(opto_visit ?opto)
								(therapy_visit ?therapy)
								(pcp_visit ?pcp)
	
	)
	(modify ?s (status high))
)

(defrule pt_no_visit ;rule if the patient does not exisit in the schedule
	?s <- (collect_triage (status lookup))
	
	?l <- (active_patient (patient_name ?name)
								 (patient_dob ?dob)
			)
			
			
	?p <- (patient (patient_id ?pid)
						(patient_name ?name)
						(patient_dob ?dob)
						(patient_vip ?vip)
			)
	
	(not (visit_information (patient_id ?pid)))
	
	=>
	
	(printout t "--------" crlf)
	(printout t "This patient is a walk-in and does not have a visit." crlf)
	(printout t "ID: " ?pid crlf)
	(printout t "Name: " ?name crlf)
	(printout t "DOB: " ?dob crlf)
	(printout t "VIP? " ?vip crlf)
	(printout t "--------" crlf)
	
	(modify ?l (patient_id ?pid)
				  (patient_vip ?vip)
				  (has_visit no))
	(modify ?s (status high))
)

(defrule pt_not_exist ;rule if the patient is not elgible for Clinic Y services
	?s <- (collect_triage (status lookup))
	
	?l <- (active_patient (patient_name ?name)
								 (patient_dob ?dob)
			)
	
	(not (patient (patient_name ?name)
						(patient_dob ?dob)))
	
	=>
	
	(printout t "--------" crlf)
	(printout t "This patient is not in the system. Please contact your clinic manager." crlf)
	(printout t "--------" crlf)
	(modify ?s (status done))
)


;;--------------------------------------
;; HIGH PRIORITY PATIENT WORKFLOW

(defrule high_pri_triage ;collects information related to high priority determination
	
	?s <- (collect_triage (status high))
	?p <- (active_patient)
	
	=>
	
	(printout t "Is the patient visibliy bleeding? ")
   	(bind ?bleeding (read))
   (printout t "Is the patient complaining of chest pain? ")
   	(bind ?chest (read))
   (printout t "Is the patient visibly distressed? ")
   	(bind ?distressed (read))
   ;(printout t "Is the patient a VIP? ")
   	;(bind ?vip (read))
   	
   (modify ?p
        (is_bleeding ?bleeding)
        (chest_pain ?chest)
        (is_distressed ?distressed)
        ;(patient_vip ?vip)
    )
    
    (modify ?s (status chk_high))  
)

(defrule is_high_priority ;rule for if the patient is high priority

	?s <- (collect_triage (status chk_high))
	
	(or
		(active_patient (is_bleeding yes))
		(active_patient (chest_pain yes))
		(active_patient (is_distressed yes))
		(active_patient (patient_vip yes))
	)
	
	?f <- (triage
				(triage_priority unknown)
				(triage_action "unknown")
			)
	=>
	
	(modify ?s (status done))
	(modify ?f (triage_priority high)
				  (triage_action "Room the patient immediately and alert a provider")
	)
)

(defrule isnot_high_priority ;rule for if the patient is not high priority
	
	?s <- (collect_triage (status chk_high))
	(and
		(active_patient (is_bleeding no))
		(active_patient (chest_pain no))
		(active_patient (is_distressed no))
		(active_patient (patient_vip no))
	)	
	=>
	
	(modify ?s (status schedule))

)

;;--------------------------------------
;; CHECK SCHEDULE

(defrule no_visit ;rule to change status if the patient has no visit
	
	(active_patient (has_visit no))
	
	?s <- (collect_triage (status schedule))
	
	=>
	
	(modify ?s (status no_appt))
)

(defrule yes_visit ;rule to change status if the patient has a visit scheduled
	
	(active_patient (has_visit yes))
	
	?s <- (collect_triage (status schedule))
	
	=>
	
	(modify ?s (status yes_appt))
)

;;--------------------------------------
;; NO APPT. PATIENT WORKFLOW

(defrule has_vist_check ;collects information related to the pt's schedule status, if unknown

	?s <- (collect_triage (status no_appt))
	
	?p <- (active_patient)
	
	?a <- (active_visit (opto_visit unknown)
							  (therapy_visit unknown)
		                 (pcp_visit unknown))

	
	=>
	
   (printout t "Is the patient here for an optometry visit? ")
   	(bind ?opto (read))
   (printout t "Is the patient here for a therapy appointment? ")
   	(bind ?therapy (read))
   (printout t "Is the patient here for a primary care appointment? ")
   	(bind ?pcp (read))
   	
   	
   (modify ?a (opto_visit ?opto)
   			  (therapy_visit ?therapy)
   			  (pcp_visit ?pcp)	
   )
   
   (modify ?s (status chk_sch)) 

)


(defrule no_appt_info ;rule if the patient has no appointment information

	?s <- (collect_triage (status chk_sch))
	
	?p <- (active_patient)
	
	?a <- (appt_avaliable)
	
	=>
	
	(printout t "Are the patient's symptoms related to a health event today? ")
		(bind ?symptoms (read))
	(printout t "Are there avaliable appointments today? ")
		(bind ?avali (read))
		
	(modify ?p (health_event ?symptoms))
	(modify ?a (open_appt ?avali))
	(modify ?s (status done))
)

(defrule no_health_event ;rule for if the patient has a symptom related to a heath event today and there are no appts avaliable
		(and
			(active_patient (health_event yes))
			(appt_avaliable (open_appt no))
		 )

	
	?f <- (triage (triage_priority unknown))
	
	=>
	
	(modify ?f (triage_priority medium)
				  (triage_action "This patient may need to be seen today even if there are no open appointments. Contact the Nurse Lane Provider for further instructions.")
	)
)

(defrule yes_health_event ;rule for if the patient has a symptom related to a heath event today and there are appts avaliable 
		(and
			(active_patient (health_event yes))
			(appt_avaliable (open_appt yes))
		 )
	
	?f <- (triage (triage_priority unknown))
	
	=>
	
	(modify ?f (triage_priority medium)
				  (triage_action "This patient may need to be seen today, schedule them in the next open appointment.")
	)
)

(defrule health_event_none ;rule for if the patient has no symptom related to a health event
	(or
		(and
			(active_patient (health_event no))
			(appt_avaliable (open_appt no))
		 )
		 (and
			(active_patient (health_event no))
			(appt_avaliable (open_appt yes))
		 )
	)
	
	?f <- (triage (triage_priority unknown))
	
	=>
	
	(modify ?f (triage_priority low)
				  (triage_action "This patient needs to be scheudled for a future date with their primary care provider")
	)
)


;;--------------------------------------
;; HAS APPT. PATIENT WORKFLOW

(defrule has_appt_info ;collects information needed for if the patient has an appointment
	(collect_triage (status yes_appt))
	?s <- (collect_triage (status yes_appt))
	
	?p <- (active_patient)
	
	=>
	
	(printout t "Is the patient more than 10 minutes early or 10 minutes late? ")
		(bind ?early (read))
		
	(modify ?p (is_early ?early))
	(modify ?s (status done))
)

(defrule yes_early ;rule for if the patient is early/late OR here for therapy/opto
	(collect_triage (status done))
	(active_patient (has_visit yes))
	(or
		(active_patient (is_early yes))
		(active_visit (opto_visit yes))
		(active_visit (therapy_visit yes))
	)
	
	?f <- (triage (triage_priority unknown))
	
	=>
	
	(modify ?f (triage_priority low)
				  (triage_action "Contact the patient's provider about their arrival and await further instructions."))

)

(defrule no_early ;rule for if the pateint is here for PCP and not early
	(collect_triage (status done))
	(active_patient (has_visit yes))
	(and
		(active_patient (is_early no))
		(active_visit (pcp_visit yes))
	)

	?f <- (triage (triage_priority unknown))
	
	=>
	
	(modify ?f (triage_priority low)
				  (triage_action "Routinely scheduled patients should be roomed in order of arrival in relation to other scheudled patients."))

)

;;--------------------------------------
;; PRINT ACTION

(defrule triage_priority ;prints the triage priority and action
	(triage (triage_priority ?priority & ~unknown)
			  (triage_action ?action))
	
	(collect_triage (status done))
	
	=> 
	(printout t "--------" crlf)
	(printout t "Priority: " ?priority crlf
					"Action: " ?action crlf)
	(printout t "--------" crlf)
	
)
	
	
