import { LightningElement,api } from 'lwc';

export default class QuoteSummaryOutput extends LightningElement {
    @api value; // The full QuoteSummaryWrapper object passed as `value`

    isOpen = {
    quoteOverview: true,
    products: true,
    insuredLives: false,
    beneficiaries: false,
    premiumSummaryLT: true,
    quoteOverviewAuto: true,
    vehicles: true,
    drivers: false,
    premiumSummaryAuto: true
};

toggleSection(event) {
    const section = event.currentTarget.dataset.section;
    this.isOpen = { ...this.isOpen, [section]: !this.isOpen[section] };
}

// Getters for toggle icons
get toggleIconQuoteOverview() { return this.isOpen.quoteOverview ? '▼' : '▶'; }
get toggleIconProducts() { return this.isOpen.products ? '▼' : '▶'; }
get toggleIconInsuredLives() { return this.isOpen.insuredLives ? '▼' : '▶'; }
get toggleIconBeneficiaries() { return this.isOpen.beneficiaries ? '▼' : '▶'; }
get toggleIconPremiumSummaryLT() { return this.isOpen.premiumSummaryLT ? '▼' : '▶'; }

get toggleIconQuoteOverviewAuto() { return this.isOpen.quoteOverviewAuto ? '▼' : '▶'; }
get toggleIconVehicles() { return this.isOpen.vehicles ? '▼' : '▶'; }
get toggleIconDrivers() { return this.isOpen.drivers ? '▼' : '▶'; }
get toggleIconPremiumSummaryAuto() { return this.isOpen.premiumSummaryAuto ? '▼' : '▶'; }

vehicleStates = {};

toggleVehicle(event) {
    const vehicleKey = event.currentTarget.dataset.vehicle;
    this.vehicleStates = {
        ...this.vehicleStates,
        [vehicleKey]: !this.vehicleStates[vehicleKey]
    };
}

    get hasValue() {
        return this.value !== undefined && this.value !== null;
    }

    get currencyCode() {
        return this.value?.quoteOverview?.currencyCode || '';
    }

    formatCurrency(amount) {
        if (amount === null || amount === undefined || amount === '') return null;
        return `${amount} ${this.currencyCode}`;
    }

    get isAutoQuote() {
        return (
            this.value &&
            this.value.quoteOverview &&
            this.value.quoteOverview.quoteType === 'Multi Auto'
        );
    }

    get isLevelTerm() {
        return (
            this.value &&
            this.value.quoteOverview &&
            this.value.quoteOverview.quoteType === 'Level Term Life'
        );
    }


    get driversWithKey() {
        if (!this.value || !this.value.drivers) return [];
        return this.value.drivers
            .filter(driver =>
                driver.firstName || driver.lastName || driver.dob || driver.gender
            )
            .map((driver, idx) => ({
                ...driver,
                _key: `driver-${idx}`
            }));
    }

    get vehiclesWithCoverageKeys() {
        if (!this.value || !this.value.vehicles) return [];

        const labelMap = {
            autoRentalDays: 'Rental Coverage Days',
            autoRentalLimClmCov: 'Rental Limit Per Claim',
            autoMedPayLimClmCov: 'Medical Payment Limit',
            autoCompDedClmCov: 'Comprehensive Deductible',
            autoCollDedClmCov: 'Collision Deductible',
            autoUMLimit: 'Uninsured Motorist Limit',
            autoBIPDLimit: 'BI/PD Combined Limit',
            autoBILimClm: 'BI Limit Per Claim',
            autoBILimClmCov: 'BI Coverage Limit',
            autoPDLimClm: 'Property Damage Limit'
        };

        return this.value.vehicles
            .filter(v => v.vehicleMake || v.vehicleModel || v.vehicleYear)
            .map((vehicle, idx) => {
                let coverages = (vehicle.coverages || [])
                    .filter(cov => cov.productName || cov.totalPremium || cov.deductibles)
                    .map((coverage, cidx) => {
                        let deductibleArray = [];
                        if (coverage.deductibles) {
                            deductibleArray = Object.entries(coverage.deductibles)
                                .filter(([key, val]) => key && val != null && val !== '')
                                .map(([key, val]) => ({
                                    key: labelMap[key] || key,
                                    value: this.formatCurrency(val)
                                }));
                        }
                        return {
                            ...coverage,
                            _key: `coverage-${cidx}`,
                            totalPremium: this.formatCurrency(coverage.totalPremium),
                            deductibleArray
                        };
                    });

                const key = vehicle.vin || `vehicle-${idx}`;
                const isOpen = this.vehicleStates[key] || false;

                return {
                    ...vehicle,
                    _key: key,
                    vehicleValue: this.formatCurrency(vehicle.vehicleValue),
                    coverages,
                    isOpen,
                    toggleIcon: isOpen ? '▼' : '▶'
                };
            });
    }


   get insuredLivesWithKey() {
        if (!this.value?.products) return [];

        return this.value.products
            .flatMap((product, pIdx) =>
                (product.insuredLife || []).map((life, i) => ({
                    ...life,
                    _key: `life-${pIdx}-${i}`
                }))
            );
    }

    get beneficiariesWithKey() {
        if (!this.value?.products) return [];

        return this.value.products
            .flatMap((product, pIdx) =>
                (product.beneficiaries || []).map((ben, i) => ({
                    ...ben,
                    _key: `ben-${pIdx}-${i}`
                }))
            );
    }
    get productsWithFormattedPremiums() {
        if (!this.value || !this.value.products) return [];
        return this.value.products.map((product, idx) => {
            let formattedCoverages = (product.coverages || []).map((cov, cidx) => ({
                ...cov,
                _key: `coverage-${idx}-${cidx}`,
                totalPremium: this.formatCurrency(cov.totalPremium),
                faceAmount: this.formatCurrency(cov.faceAmount)
            }));

            let formattedRiders = (product.riders || []).map((rider, ridx) => ({
                ...rider,
                _key: `rider-${idx}-${ridx}`,
                totalPremium: this.formatCurrency(rider.totalPremium)
            }));

            let breakdown = product.breakdown
                ? {
                      ...product.breakdown,
                      BasePremium: this.formatCurrency(product.breakdown.basePremium),
                      ADBPremium: this.formatCurrency(product.breakdown.adbPremium),
                      ADDPremium: this.formatCurrency(product.breakdown.addPremium),
                      WOPPremium: this.formatCurrency(product.breakdown.wopPremium),
                      Premium_10Year: this.formatCurrency(product.breakdown.premiumTenYear),
                      Premium_20Year: this.formatCurrency(product.breakdown.premiumTwentyYear),
                      Premium_30Year: this.formatCurrency(product.breakdown.premiumThirtyYear)
                  }
                : null;

            return {
                ...product,
                totalPremium: this.formatCurrency(product.totalPremium),
                coverages: formattedCoverages,
                riders: formattedRiders.length == 0?null:formattedRiders,
                breakdown
            };
        });
    }

    get formattedTotalPremium() {
        const total = this.value?.premiumSummary?.total;
        return this.formatCurrency(total);
    }
    get formattedTotalTax() {
        const total = this.value?.premiumSummary?.totalTax;
        return this.formatCurrency(total);
    }
    get formattedStandardPremium() {
        const total = this.value?.premiumSummary?.standardPremium;
        return this.formatCurrency(total);
    }
}