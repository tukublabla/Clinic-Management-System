import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getAllAppointments from '@salesforce/apex/DoctorController.getAllAppointments';
import { refreshApex } from '@salesforce/apex';

export default class DoctorAppointments extends NavigationMixin(LightningElement) {

    appointments = [];
    wiredAppointmentsResult;

    @wire(getAllAppointments)
    wiredAppointments(result) {
        this.wiredAppointmentsResult = result;
        if (result.data) {
            this.appointments = result.data.map(appt => {
                let formattedDate = '-';
                if (appt.Appointment_Date_Time__c) {
                    const dt = new Date(appt.Appointment_Date_Time__c);
                    formattedDate = new Intl.DateTimeFormat('en-US', {
                        dateStyle: 'medium',
                        timeStyle: 'short'
                    }).format(dt);
                }

                return {
                    ...appt,
                    patientName: appt.Patient_Name__r ? appt.Patient_Name__r.Name : '-',
                    recordUrl: `/lightning/r/Appointment__c/${appt.Id}/view`,
                    patientUrl: appt.Patient_Name__c ? `/lightning/r/Patient__c/${appt.Patient_Name__c}/view` : '#',
                    displayDateTime: formattedDate
                };
            });
        } else if (result.error) {
            console.error('Error loading appointments:', JSON.stringify(result.error));
        }
    }
}