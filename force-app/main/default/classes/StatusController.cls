public class StatusController { 

@AuraEnabled
public static void startConsultation(Id appointmentId) {
    Appointment__c appt = [
        SELECT Id, Status__c, Actual_Appointment_Date_Time__c
        FROM Appointment__c
        WHERE Id = :appointmentId
        LIMIT 1
    ];

    appt.Status__c = 'On-going';
    appt.Actual_Appointment_Date_Time__c = System.now();

    update appt;
}
@AuraEnabled
    public static void completeConsultation(Id appointmentId) {
        Appointment__c appt = [
            SELECT Id, Status__c, Actual_Appointment_End_Date_Time__c
            FROM Appointment__c
            WHERE Id = :appointmentId
            LIMIT 1
        ];

        appt.Status__c = 'Completed';
        appt.Actual_Appointment_End_Date_Time__c = System.now();

        update appt;
    }

}