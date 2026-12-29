import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const SEARCH_DEBOUNCE_MS = 250;

/**
 * Reusable filterable bulk-action datatable.
 * Emits a `bulkaction` CustomEvent with `{ recordIds }` so parent components
 * can wire any imperative Apex method without hardcoding an object schema.
 */
export default class RecordActionTable extends LightningElement {
    @api title = 'Records';
    @api actionLabel = 'Process Selected';
    @api records = [];
    @api columns = [];
    @api statusField = 'Status';
    @api searchFields = ['Name'];
    @api isLoading = false;

    searchTerm = '';
    debouncedTerm = '';
    statusFilter = 'ALL';
    selectedIds = [];
    debounceTimer;

    disconnectedCallback() {
        clearTimeout(this.debounceTimer);
    }

    get statusOptions() {
        const values = new Set();
        (this.records || []).forEach((row) => {
            const val = row[this.statusField];
            if (val) values.add(val);
        });
        return [
            { label: 'All', value: 'ALL' },
            ...Array.from(values).sort().map((v) => ({ label: v, value: v }))
        ];
    }

    get filteredRows() {
        const term = this.debouncedTerm.trim().toLowerCase();
        return (this.records || []).filter((row) => {
            if (this.statusFilter !== 'ALL' && row[this.statusField] !== this.statusFilter) {
                return false;
            }
            if (!term) return true;
            return this.searchFields.some((field) => {
                const value = row[field];
                return value && String(value).toLowerCase().includes(term);
            });
        });
    }

    get hasRows() {
        return this.filteredRows.length > 0;
    }

    get selectedCount() {
        return this.selectedIds.length;
    }

    get isActionDisabled() {
        return this.isLoading || this.selectedIds.length === 0;
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        clearTimeout(this.debounceTimer);
        this.debounceTimer = setTimeout(() => {
            this.debouncedTerm = this.searchTerm;
        }, SEARCH_DEBOUNCE_MS);
    }

    handleStatusChange(event) {
        this.statusFilter = event.detail.value;
    }

    handleRowSelection(event) {
        this.selectedIds = event.detail.selectedRows.map((row) => row.Id);
    }

    handleBulkAction() {
        if (this.selectedIds.length === 0) {
            return;
        }
        const count = this.selectedIds.length;
        this.dispatchEvent(
            new CustomEvent('bulkaction', {
                detail: { recordIds: [...this.selectedIds] }
            })
        );
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Action queued',
                message: `${count} record(s) submitted for processing.`,
                variant: 'success'
            })
        );
        this.selectedIds = [];
    }
}
