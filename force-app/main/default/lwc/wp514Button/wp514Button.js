import { LightningElement, api } from 'lwc';
import generateWP514 from '@salesforce/apex/WorkpaperService.generateWP514';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Wp514Button extends LightningElement {
    @api recordId;

    handleGenerate() {
        generateWP514({ statementId: this.recordId })
            .then(result => {
                this.showToast('Success', 'WP-514 generated successfully!', 'success');

                // 🔹 Tell wizard to go next
                this.dispatchEvent(new CustomEvent('generated', { detail: { wpId: result.Id } }));
            })
            .catch(error => {
                const msg = error?.body?.message || error.message;
                this.showToast('Error', msg, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
