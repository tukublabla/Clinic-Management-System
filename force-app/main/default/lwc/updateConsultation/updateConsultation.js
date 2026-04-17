import { LightningElement, wire } from 'lwc';
import getUpdateConsultations from '@salesforce/apex/AppointmentController.getUpdateConsultations'; 
import updateConsultation from '@salesforce/apex/AppointmentController.updateConsultation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class UpdateConsultation extends LightningElement {

    wiredData;
    appointments;

    showForm = false;
    selectedId;

    startTime;
    endTime;
    outcome;

    outcomeOptions = [
        { label: 'Requires New Appointment', value: 'Requires New Appointment' },
        { label: 'No Further Appointment, Services Added', value: 'No Further Appointment, Services Added' },
        { label: 'No Further Appointment, No Services Added', value: 'No Further Appointment, No Services Added' }
    ];

    columns = [
        { label: 'Appointment ID', fieldName: 'Name' },
        { label: 'Patient Name', fieldName: 'Patient_Name__c' },
        { label: 'Status', fieldName: 'Status__c' },
        {
            type: 'button',
            typeAttributes: {
                label: 'Update Consultation',
                name: 'update',
                variant: 'brand'
            }
        }
    ];

    // ❗ Removed this because getUpdateConsultations does not exist
     @wire(getUpdateConsultations)
     wiredResult(result) {
         this.wiredData = result;
        if (result.data) {
             this.appointments = result.data;
         }
     }

    handleRowAction(event) {
        this.selectedId = event.detail.row.Id;
        this.showForm = true;
    }

    handleChange(event) {
        const field = event.target.name;
        this[field] = event.target.value;
    }

    handleSave() {
        updateConsultation({
            appointmentId: this.selectedId,
            startTime: this.startTime,
            endTime: this.endTime,
            outcome: this.outcome
        })
        .then(() => {
            this.showToast('Success', 'Consultation Updated', 'success');
            this.showForm = false;
            return refreshApex(this.wiredData);
        })
        .catch(error => {
            this.showToast('Error', error.body?.message || 'Error occurred', 'error');
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}