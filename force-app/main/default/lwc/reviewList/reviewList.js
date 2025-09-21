import { LightningElement, api, wire, track } from 'lwc';
import getReviews from '@salesforce/apex/ReviewController.getReviews';
import updateReviewStatus from '@salesforce/apex/ReviewController.updateReviewStatus';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class ReviewList extends LightningElement {
    @api recordId;
    @track reviews;
    @track error;
    @track noReviews = false;
    wiredReviewsResult;

    @wire(getReviews, { statementId: '$recordId' })
    wiredReviews(result) {
        this.wiredReviewsResult = result;
        if (result.data) {
            this.reviews = result.data;
            this.error = undefined;
            this.noReviews = result.data.length === 0;
        } else if (result.error) {
            this.error = result.error.body ? result.error.body.message : result.error;
            this.reviews = undefined;
            this.noReviews = true;
        }
    }

    handleApprove(event) {
        let reviewId = event.target.dataset.id;
        this.updateStatus(reviewId, 'Approved');
    }

    handleReject(event) {
        let reviewId = event.target.dataset.id;
        this.updateStatus(reviewId, 'Rejected');
    }

    updateStatus(reviewId, status) {
        updateReviewStatus({ reviewId: reviewId, newStatus: status })
            .then(() => {
                this.showToast('Success', `Review ${status} successfully`, 'success');
                return refreshApex(this.wiredReviewsResult);
            })
            .catch(error => {
                const msg = error?.body?.message || error.message || 'Unknown error';
                this.showToast('Error', msg, 'error');
                console.error('Update Error:', error);
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}
