trigger AppointmentTrigger on Appointment__c (before insert, before update, after insert, after update) {
    if(Trigger.isBefore){
        if(Trigger.isInsert || Trigger.isUpdate){
            AppointmentTriggerHandler.preventDoubleBooking(Trigger.new);
        }
    }
    
    if(Trigger.isAfter){
        if(Trigger.isInsert || Trigger.isUpdate){
            AppointmentTriggerHandler.shareWithDoctor(Trigger.new);
        }
    }
    if(Trigger.isBefore){
    if(Trigger.isInsert || Trigger.isUpdate){
        AppointmentTriggerHandler.setDoctorUser(Trigger.new);
        AppointmentTriggerHandler.preventDoubleBooking(Trigger.new);
    }
}
}