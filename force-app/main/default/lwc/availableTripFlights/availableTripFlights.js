import getAvailableFlights from '@salesforce/apex/AvailableTripFlightsController.getAvailableFlights';

    import TRIP_ID_FIELD from '@salesforce/schema/Trip__c.Id';
    import FLIGHT_FIELD from '@salesforce/schema/Trip__c.Flight__c';
    import PREFERRED_TRIP_START_FIELD from '@salesforce/schema/Trip__c.PreferredTripStart__c';

    import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
    import {ShowToastEvent} from 'lightning/platformShowToastEvent';
    import {LightningElement, api, wire} from 'lwc';

    export default class AvailableTripFlights extends LightningElement {
        @api recordId;

        preferredDate;
        flightId;

        flights = [];
        selectedFlightId;

        isLoading = true;
        error = '';

        get noFlightsMessage() {
            return this.flights.length === 0 ? 'No available flights found.' : '';
        }

        get flightOptions() {
            return this.flights.map(flight => {
                return {
                    label: `${flight.Name} (${this.formatDate(flight.Start__c)})`,
                    value: flight.Id
                };
            });
        }

        @wire(getRecord, { recordId: '$recordId', fields: [PREFERRED_TRIP_START_FIELD, FLIGHT_FIELD] })
        wiredTrip({ error, data }) {
            if (data) {
                const newDate = getFieldValue(data, PREFERRED_TRIP_START_FIELD),
                    newFlight = getFieldValue(data, FLIGHT_FIELD);
console.log('update');

                if (newDate !== this.preferredDate || newFlight !== this.flightId) {
console.log('change');
                    this.preferredDate = newDate;
                    this.flightId = newFlight;

                    this.loadFlights();
                }
                this.error = undefined;
            } else if (error) {
                this.error = error.body ? error.body.message : error;
            }
        }

        // @wire(getRecord, { recordId: '$recordId', fields: [PREFERRED_TRIP_START_FIELD, FLIGHT_FIELD] })
        // loadFlights({ error, data }) {
        //     this.isLoading = true;
        //     if (data) {
        //         getAvailableFlights({desiredStartDate: this.preferredDate})
        //             .then(result => {
        //                 this.flights = result;
        //                 this.selectedFlightId = '';
        //             })
        //             .catch(error => {
        //                 this.showToast('Error', error.body.message, 'error');
        //             })
        //     } else if (error) {
        //         this.error = error.body ? error.body.message : error;
        //     }
        //     this.isLoading = false;
        // }

        loadFlights() {
console.log('reloadData ');

            this.isLoading = true;

            getAvailableFlights({ desiredStartDate: this.preferredDate })
                .then(result => {
                    this.flights = result;
                    this.selectedFlightId = '';
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                })
                .finally(() => {
                    this.isLoading = false;
                });
        }

        handleFlightChange(event) {
            this.selectedFlightId = event.detail.value;
        }

        handleSave() {
            this.isLoading = true;
            if (!this.selectedFlightId) {
                this.showToast('Error', 'Select a flight.', 'error');
                return;
            }

            const fields = {};
            fields[TRIP_ID_FIELD.fieldApiName] = this.recordId;
            fields[FLIGHT_FIELD.fieldApiName] = this.selectedFlightId;

            updateRecord({ fields })
                .then(() => {
                    this.showToast('Successful', 'Trip updated with the selected flight.', 'success');
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                })
                .finally(() => {
                    this.selectedFlightId = undefined;
                    this.isLoading = false;
            });
        }

        showToast(title, message, variant) {
            this.dispatchEvent(new ShowToastEvent({
                 title: title, message: message, variant:variant
            }));
        }

        formatDate(dateString) {
            if (!dateString) return '';
            const date = new Date(dateString);
            return date.toLocaleDateString('en-US');
        }
    }