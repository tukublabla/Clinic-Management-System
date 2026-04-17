import { LightningElement, api } from 'lwc';
import completeConsultation from '@salesforce/apex/StatusController.completeConsultation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CompleteConsultation extends LightningElement {

    @api recordId;

    handleCompleteConsultation() {
        completeConsultation({ appointmentId: this.recordId })
            .then(() => {
                this.showToast('Success', 'Consultation completed successfully', 'success');
                
                // ✅ Notify Parent that completion is successful
                this.dispatchEvent(new CustomEvent('consultationcompleted', {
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