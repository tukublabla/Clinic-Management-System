import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class DoctorNotes extends LightningElement {
    @api recordId;

    handleSubmit() {
        
        
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Notes saved successfully',
                    variant: 'success'
                })
            );
    }

    
}