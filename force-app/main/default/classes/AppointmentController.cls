public class AppointmentController {

    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getMissedAppointments() {
    // 1. Calculate the time 1 hour ago from right now
    DateTime oneHourAgo = DateTime.now().addHours(-1);

    return [
        SELECT Id, Name, Appointment_Date_Time__c, Patient_Name__r.Name, Status__c
        FROM Appointment__c
        WHERE Status__c = 'Scheduled'
        // 2. Compare the appointment time against the 1-hour buffer
        AND Appointment_Date_Time__c < :oneHourAgo
        ORDER BY Appointment_Date_Time__c DESC
    ];
}

    @AuraEnabled
    public static void markNoShow(Id appointmentId) {
        Appointment__c appt = [
            SELECT Id, Status__c
            FROM Appointment__c
            WHERE Id = :appointmentId
            LIMIT 1
        ];

        appt.Status__c = 'No-Show';
        update appt;
    }
    @AuraEnabled
public static void updateConsultation(
    Id appointmentId,
    DateTime startTime,
    DateTime endTime,
    String outcome
) {
    Appointment__c appt = [
        SELECT Id
        FROM Appointment__c
        WHERE Id = :appointmentId
        LIMIT 1
    ];

    appt.Actual_Appointment_Date_Time__c = startTime;
    appt.Actual_Appointment_End_Date_Time__c = endTime;
    appt.Appointment_Outcome__c = outcome;
    appt.Status__c = 'Completed';

    update appt;
} 
    @AuraEnabled(cacheable=true)
public static List<Appointment__c> getUpdateConsultations() {
    
    
    
    return [
        SELECT Id, Name, Status__c, Patient_Name__c,
               Appointment_Date_Time__c
        FROM Appointment__c
        WHERE Status__c = 'On-going'
        AND Appointment_Date_Time__c < TODAY
    ];
}


    
}