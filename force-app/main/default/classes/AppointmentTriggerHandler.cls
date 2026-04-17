public class AppointmentTriggerHandler {

    public static void preventDoubleBooking(List<Appointment__c> newAppointments) {

        Set<Id> doctorIds = new Set<Id>();
        Set<Datetime> appointmentTimes = new Set<Datetime>();

        for(Appointment__c appt : newAppointments){
            if(appt.Doctor__c != null && appt.Appointment_Date_Time__c != null){
                doctorIds.add(appt.Doctor__c);
                appointmentTimes.add(appt.Appointment_Date_Time__c);
            }
        }

        List<Appointment__c> existingAppointments = [
            SELECT Id, Doctor__c, Appointment_Date_Time__c
            FROM Appointment__c
            WHERE Doctor__c IN :doctorIds
            AND Appointment_Date_Time__c IN :appointmentTimes
        ];

        for(Appointment__c newAppt : newAppointments){
            for(Appointment__c existing : existingAppointments){

                if(newAppt.Doctor__c == existing.Doctor__c &&
                   newAppt.Appointment_Date_Time__c == existing.Appointment_Date_Time__c &&
                   newAppt.Id != existing.Id){

                    newAppt.addError('Doctor already has an appointment at this time!');
                }
            }
        }
    }
    public static void shareWithDoctor(List<Appointment__c> appointments) {

    Set<Id> doctorIds = new Set<Id>();
    Set<Id> appointmentIds = new Set<Id>();

    for (Appointment__c appt : appointments) {
        if (appt.Doctor__c != null) {
            doctorIds.add(appt.Doctor__c);
            appointmentIds.add(appt.Id);
        }
    }

    Map<Id, Doctor__c> doctorMap = new Map<Id, Doctor__c>(
        [SELECT Id, User__c FROM Doctor__c WHERE Id IN :doctorIds]
    );

    //  Get already existing shares
    Map<String, Appointment__Share> existingShares = new Map<String, Appointment__Share>();

    for (Appointment__Share sh : [
        SELECT ParentId, UserOrGroupId
        FROM Appointment__Share
        WHERE ParentId IN :appointmentIds
    ]) {
        existingShares.put(sh.ParentId + '-' + sh.UserOrGroupId, sh);
    }

    List<Appointment__Share> sharesToInsert = new List<Appointment__Share>();

    for (Appointment__c appt : appointments) {

        if (appt.Doctor__c != null && doctorMap.containsKey(appt.Doctor__c)) {

            Doctor__c doc = doctorMap.get(appt.Doctor__c);

            if (doc.User__c != null) {

                String key = appt.Id + '-' + doc.User__c;

                //  Avoid duplicate sharing
                if (!existingShares.containsKey(key)) {

                    Appointment__Share share = new Appointment__Share();
                    share.ParentId = appt.Id;
                    share.UserOrGroupId = doc.User__c;
                    share.AccessLevel = 'Edit';
                    share.RowCause = Schema.Appointment__Share.RowCause.Manual;

                    sharesToInsert.add(share);
                }
            }
        }
    }

    if (!sharesToInsert.isEmpty()) {
        insert sharesToInsert;
    }
}
    public static void setDoctorUser(List<Appointment__c> appointments) {

    Set<Id> doctorIds = new Set<Id>();

    for (Appointment__c appt : appointments) {
        if (appt.Doctor__c != null) {
            doctorIds.add(appt.Doctor__c);
        }
    }

    Map<Id, Doctor__c> doctorMap = new Map<Id, Doctor__c>(
        [SELECT Id, User__c FROM Doctor__c WHERE Id IN :doctorIds]
    );

    for (Appointment__c appt : appointments) {
        if (appt.Doctor__c != null && doctorMap.containsKey(appt.Doctor__c)) {
            appt.Doctor_User__c = doctorMap.get(appt.Doctor__c).User__c;
        }
    }
}

}