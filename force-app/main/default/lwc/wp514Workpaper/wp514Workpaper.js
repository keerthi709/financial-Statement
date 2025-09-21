import { LightningElement, api, wire, track } from 'lwc';
import getLineItems from '@salesforce/apex/WorkpaperController.getLineItems';

const columns = [
    { label: 'GL Code', fieldName: 'GLCode', type: 'text' },
    { label: 'Account Name', fieldName: 'AccountName', type: 'text' },
    { label: 'Current Year', fieldName: 'CurrentYear', type: 'currency' },
    { label: 'Prior Year', fieldName: 'PriorYear', type: 'currency' },
    {
        label: 'Variance %',
        fieldName: 'VarianceFormatted',
        type: 'text',
        cellAttributes: {
            class: { fieldName: 'varianceClass' }   // ✅ dynamic color
        }
    },
    { label: 'Category', fieldName: 'Category', type: 'text' }
];

export default class Wp514Workpaper extends LightningElement {
    @api recordId;
    @track lineItems = [];
    @track columns = columns;
    @track error;

    @wire(getLineItems, { statementId: '$recordId' })
    wiredLineItems({ error, data }) {
        if (data) {
            this.lineItems = data.map(row => {
                let cls = '';
                if (row.VarianceColor === 'red') {
                    cls = 'slds-text-color_error';
                } else if (row.VarianceColor === 'green') {
                    cls = 'slds-text-color_success';
                }
                return { ...row, varianceClass: cls };
            });
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.lineItems = [];
        }
    }
}
