import { LightningElement, wire, track } from 'lwc';
import getMissedAppointments from '@salesforce/apex/AppointmentController.getMissedAppointments';
import markAsNoShow from '@salesforce/apex/AppointmentController.markNoShow';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class NoShowManager extends LightningElement {

    @track appointments;
    wiredResult;

    columns = [
        { label: 'Appointment ID', fieldName: 'Name' },
        { label: 'Patient Name', fieldName: 'patientName' },
        { label: 'Date Time', fieldName: 'Appointment_Date_Time__c', type: 'date' },
        {
            type: 'button',
            typeAttributes: {
                label: 'Mark No Show',
                name: 'no_show',
                variant: 'destructive'
            }
        }
    ];

    @wire(getMissedAppointments)
    wiredAppointments(result) {
        this.wiredResult = result;

        if (result.data) {
            this.appointments = result.data.map(row => {
                return {
                    ...row,
                    patientName: row.Patient_Name__r ? row.Patient_Name__r.Name : ''
                };
            });
        }
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'no_show') {
            this.markNoShow(row.Id);
        }
    }

    markNoShow(appointmentId) {
        markAsNoShow({ appointmentId })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Marked as No Show',
                        variant: 'success'
                    })
                );
                return refreshApex(this.wiredResult);
            })
            .catch(error => {
                console.error(error);
            });
    }
}