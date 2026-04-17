import { LightningElement, wire, track } from 'lwc';
import getMissedAppointments from '@salesforce/apex/DoctorController.getMissedAppointments';
import markNoShow from '@salesforce/apex/DoctorController.markNoShow';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class MissedAppointments extends LightningElement {

    @track appointments = [];
    wiredResult;

    get hasAppointments() {
        return this.appointments.length > 0;
    }

    @wire(getMissedAppointments)
    wiredAppointments(result) {
        this.wiredResult = result;
        if (result.data) {
            this.appointments = result.data.map(appt => ({
                ...appt,
                patientName: appt.Patient_Name__r ? appt.Patient_Name__r.Name : '-',
                recordUrl: `/lightning/r/Appointment__c/${appt.Id}/view`,
                patientUrl: appt.Patient_Name__c ? `/lightning/r/Patient__c/${appt.Patient_Name__c}/view` : '#'
            }));
        }
        if (result.error) {
            console.error('Error:', JSON.stringify(result.error));
        }
    }

    handleMarkNoShow(event) {
        const appointmentId = event.target.dataset.id;

        markNoShow({ appointmentId })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Appointment marked as No Show',
                        variant: 'success'
                    })
                );
                return refreshApex(this.wiredResult);
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error.body ? error.body.message : 'Something went wrong',
                        variant: 'error'
                    })
                );
            });
    }
}