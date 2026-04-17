public with sharing class NurseController {

    @AuraEnabled
    public static Id createPatient(String patientName, String phone, Integer age, String email, String gender, String address) {
        Patient__c p = new Patient__c();
        p.Name = patientName;
        p.Phone__c = phone;
        p.Age__c = age;
        p.Email__c = email;
        p.Gender__c = gender;
        p.Address__c = address;

        insert p;
        return p.Id;
    }
    

    // Create Appointment
    @AuraEnabled
public static Id createAppointment(Id patientId, Id doctorId, DateTime appointmentDateTime) {

    Appointment__c appt = new Appointment__c();

    appt.Patient_Name__c = patientId;   // your correct field
    appt.Doctor__c = doctorId;

    // Scheduled time (nurse sets this)
    appt.Appointment_Date_Time__c = appointmentDateTime;

    // Set initial status
    appt.Status__c = 'Scheduled';

    insert appt;
    return appt.Id;
}

    // Fetch Doctors
    @AuraEnabled(cacheable=true)
    public static List<Doctor__c> getDoctors() {
        return [SELECT Id, Name FROM Doctor__c];
    }
    @AuraEnabled(cacheable=true)
public static List<Patient__c> getPatients() {
    return [SELECT Id, Name FROM Patient__c LIMIT 50];
}
}