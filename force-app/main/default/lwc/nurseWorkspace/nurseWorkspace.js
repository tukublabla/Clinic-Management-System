import { LightningElement, track } from 'lwc';

export default class NurseWorkspace extends LightningElement {

    @track patientId;

    // Handle event from patientForm
    handlePatientCreated(event) {
        this.patientId = event.detail.patientId;

        console.log('Patient Created with Id:', this.patientId);
    }
}