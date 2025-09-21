import { LightningElement, api, wire, track } from 'lwc';
import getVarianceData from '@salesforce/apex/VarianceController.getVarianceData';

const columns = [
    { label: 'GL Code', fieldName: 'GLCode', type: 'text' },
    { label: 'Account Name', fieldName: 'AccountName', type: 'text' },
    { label: 'Current Year', fieldName: 'CurrentYear', type: 'currency' },
    { label: 'Prior Year', fieldName: 'PriorYear', type: 'currency' },
    { 
        label: 'Variance %', 
        fieldName: 'VariancePercent', 
        type: 'percent',
        typeAttributes: { minimumFractionDigits: 2, maximumFractionDigits: 2 },
        cellAttributes: { class: { fieldName: 'varianceClass' } }
    },
    { label: 'Category', fieldName: 'Category', type: 'text' }
];

export default class VarianceDashboard extends LightningElement {
    @api recordId;
    @track data = [];
    @track columns = columns;
    @track error;

    @wire(getVarianceData, { statementId: '$recordId' })
    wiredData({ error, data }) {
        if (data) {
            console.log('Variance Data:', JSON.stringify(data));

            this.data = data.map(row => {
                let cls = '';
                const variance = row.VariancePercent || 0;
                const category = row.Category ? row.Category.toLowerCase() : '';

                if (['sales', 'revenue'].includes(category)) {
                    cls = variance >= 0 ? 'slds-text-color_success' : 'slds-text-color_error';
                } 
                else if (['expenses', 'cogs', 'liabilities'].includes(category)) {
                    cls = variance >= 0 ? 'slds-text-color_error' : 'slds-text-color_success';
                } 
                else if (['assets'].includes(category)) {
                    cls = variance >= 0 ? 'slds-text-color_success' : 'slds-text-color_error';
                } 
                else {
                    // Default (treat as assets)
                    cls = variance >= 0 ? 'slds-text-color_success' : 'slds-text-color_error';
                }

                return { ...row, varianceClass: cls };
            });

            this.error = undefined;
        } else if (error) {
            console.error('Variance error:', error);
            this.error = error;
            this.data = [];
        }
    }

    goNext() {
        this.dispatchEvent(new CustomEvent('proceed'));
    }
}
