import { LightningElement, api } from 'lwc';

export default class StatusBadge extends LightningElement {
    @api status;

    get badgeClass() {
        if (this.status === 'Completed') {
            return 'badge badge-completed';
        } else if (this.status === 'In Progress') {
            return 'badge badge-in-progress';
        } else if (this.status === 'Not Started' || this.status === 'Waiting on someone else') {
            return 'badge badge-not-started';
        } else if (this.status === 'Deferred') {
            return 'badge badge-deferred';
        }
        return 'badge';
    }
}
