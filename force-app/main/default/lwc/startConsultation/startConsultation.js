import { LightningElement, api } from 'lwc';
import startConsultation from '@salesforce/apex/StatusController.startConsultation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class StartConsultation extends LightningElement {

    @api recordId; // Can be passed by Parent or Record Page

    handleStartConsultation() {
        startConsultation({ appointmentId: this.recordId })
            .then(() => {
                this.showToast('Success', 'Consultation started successfully', 'success');
                
                // ✅ Notify Parent that the status has changed
                this.dispatchEvent(new CustomEvent('consultationstarted', {
                    detail: { appointmentId: this.recordId }
                }));
            })
            .catch(error => {
                console.error(error); 
                if (error.body?.message) {
                    console.error('Error details:', JSON.stringify(error.body));
                    this.showToast('Error', error.body?.message || 'Error occurred', 'error');
            
                }
                else if (error.body?.pageErrors && error.body.pageErrors.length > 0) {
                    this.showToast('Error', error.body.pageErrors[0].message || 'Error occurred', 'error');
                }
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}