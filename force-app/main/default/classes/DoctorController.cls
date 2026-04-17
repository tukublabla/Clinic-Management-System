public without sharing class DoctorController {

    // Get logged in Doctor record
    private static Doctor__c getLoggedInDoctor() {
        List<Doctor__c> doctors = [
            SELECT Id, Name, User__c
            FROM Doctor__c
            WHERE User__c = :UserInfo.getUserId()
            LIMIT 1
        ];
        return doctors.isEmpty() ? null : doctors[0];
    }

    // Component 1 — TODAY'S Appointments for logged in Doctor
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAllAppointments() {
        Doctor__c doctor = getLoggedInDoctor();
        if (doctor == null) return new List<Appointment__c>();

        return [
            SELECT Id, Name, Patient_Name__r.Name,
                   Appointment_Date_Time__c, Status__c
            FROM Appointment__c
            WHERE Doctor__c = :doctor.Id
            AND DAY_ONLY(Appointment_Date_Time__c) = TODAY // ✅ Filters for today's date only
            ORDER BY Appointment_Date_Time__c DESC
        ];
    }

    // Component 2 — Missed Appointments
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getMissedAppointments() {
        Doctor__c doctor = getLoggedInDoctor();
        if (doctor == null) return new List<Appointment__c>();

        return [
            SELECT Id, Name, Patient_Name__r.Name,
                   Appointment_Date_Time__c, Status__c
            FROM Appointment__c
            WHERE Doctor__c = :doctor.Id
            AND Status__c = 'Scheduled'
            AND Appointment_Date_Time__c < :System.now()
            ORDER BY Appointment_Date_Time__c DESC
        ];
    }

    // Component 2 — Mark No Show
    @AuraEnabled
    public static void markNoShow(Id appointmentId) {
        update new Appointment__c(
            Id = appointmentId,
            Status__c = 'No-Show'
        );
    }

    // Component 3 — Search Appointment by APID
    @AuraEnabled
    public static Id searchAppointment(String appointmentName) {
        List<Appointment__c> appointments = [
            SELECT Id
            FROM Appointment__c
            WHERE Name = :appointmentName
            LIMIT 1
        ];
        return appointments.isEmpty() ? null : appointments[0].Id;
    }
}