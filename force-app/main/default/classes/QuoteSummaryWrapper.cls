/**
 * @description       : This class is a wrapper for the Quote Summary response.
 * It contains details about the quote, products, insured lives, beneficiaries, and premium summary.
 * The class is designed to be used with Salesforce's Invocable methods for easy integration with flows
 * and other automation tools. It should be noted that this class is specific to the 
 * Einstein LLM prompt template that is used for the Quote Summary generation. 
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 22-08-2025
 * @last modified by  : Debmallya Pathak
**/
public with sharing class QuoteSummaryWrapper {
    @InvocableVariable
    public QuoteOverview quoteOverview;
    @InvocableVariable
    public List<Product> products;
    @InvocableVariable
    public PremiumSummary premiumSummary;

    // ------------------ AUTO INSURANCE ADDITIONS ------------------

    @InvocableVariable
    public List<Vehicle> vehicles;

    @InvocableVariable
    public List<Driver> drivers;

    /**
     * @description       : This class represents a Vehicle in the Quote Summary. 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class Vehicle {
        @InvocableVariable
        public String vehicleName;
        @InvocableVariable
        public String vehicleYear;
        @InvocableVariable
        public String vehicleMake;
        @InvocableVariable
        public String vehicleModel;
        @InvocableVariable
        public Double vehicleValue;
        @InvocableVariable
        public String vin;
        @InvocableVariable
        public List<VehicleCoverage> coverages;
    }

    /**
     * @description       : This class represents the coverage details for a Vehicle in the Quote Summary.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class VehicleCoverage {
        @InvocableVariable
        public String productName;
        @InvocableVariable
        public Double totalPremium;
        @InvocableVariable
        public Deductibles deductibles;
    }

    /**
     * @description       : This class represents the deductibles for a Vehicle in the Quote Summary.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class Deductibles {
        @InvocableVariable
        public Integer autoRentalDays;
        @InvocableVariable
        public Double autoRentalLimClmCov;

        @InvocableVariable
        public Double autoMedPayLimClmCov;

        @InvocableVariable
        public Double autoCompDedClmCov;

        @InvocableVariable
        public Double autoCollDedClmCov;

        @InvocableVariable
        public String autoUMLimit;

        @InvocableVariable
        public String autoBIPDLimit;

        @InvocableVariable
        public Double autoBILimClm;
        @InvocableVariable
        public Double autoBILimClmCov;
        @InvocableVariable
        public Double autoPDLimClm;
    }

    /**
     * @description       : This class represents a Driver in the Quote Summary.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class Driver {
        @InvocableVariable
        public String firstName;
        @InvocableVariable
        public String lastName;
        @InvocableVariable
        public String gender;
        @InvocableVariable
        public String dob;
    }

    // ------------------ EXISTING LIFE INSURANCE STRUCTURES ------------------

    /**
     * @description       : This class represents the overview of a Quote in the Quote Summary.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class QuoteOverview {
        @InvocableVariable
        public String quoteName;
        @InvocableVariable
        public String quoteNumber;
        @InvocableVariable
        public String status;
        @InvocableVariable
        public String quoteType;
        @InvocableVariable
        public String effectiveDate;
        @InvocableVariable
        public String currencyCode;
    }

    /**
     * @description       : This class represents a Product in the Quote Summary.
     * It contains details about the product name, total premium, breakdown, coverages, and riders.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class Product {
        @InvocableVariable
        public String productName;
        @InvocableVariable
        public Double totalPremium;
        @InvocableVariable
        public Breakdown breakdown;
        @InvocableVariable
        public List<Coverage> coverages;
        @InvocableVariable
        public List<Rider> riders;
        @InvocableVariable 
        public List<InsuredLife> insuredLife;
        @InvocableVariable 
        public List<Beneficiary> beneficiaries;
    }

    /**
     * @description       : This class represents the breakdown of premiums for a Product in the Quote Summary.
     * It includes various premium types such as Base, ADB, ADD, WOP, and premiums for different term lengths.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class Breakdown {
        @InvocableVariable
        public Double basePremium;
        @InvocableVariable
        public Double adbPremium;
        @InvocableVariable
        public Double addPremium;
        @InvocableVariable
        public Double wopPremium;
        @InvocableVariable
        public Double premiumThirtyYear;
        @InvocableVariable
        public Double premiumTwentyYear;
        @InvocableVariable
        public Double premiumTenYear;
    }

    /**
     * @description       : This class represents the coverage details for a Product in the Quote Summary.
     * It includes product name, total premium, pricing source, face amount, and term length.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
     * **/           
    public class Coverage {
        @InvocableVariable
        public String productName;
        @InvocableVariable
        public Double totalPremium;
        @InvocableVariable
        public String pricingSource;
        @InvocableVariable
        public Double faceAmount;
        @InvocableVariable
        public Integer termLength;
    }

    /**
     * @description       : This class represents a Rider in the Quote Summary.
     * It includes product name and total premium for the rider.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
     **/
    public class Rider {
        @InvocableVariable
        public String productName;
        @InvocableVariable
        public Double totalPremium;
    }

    /**
     * @description       : This class represents a InsuredLife in the Quote Summary.
     * It includes product name and total premium for the rider.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
     **/
    public class InsuredLife {
        @InvocableVariable
        public String gender;
        @InvocableVariable
        public String smokerStatus;
        @InvocableVariable
        public String cancerStatus;
    }

    /**
     * @description       : This class represents a Beneficiary in the Quote Summary.
     * It includes product name and total premium for the rider.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
     **/
    public class Beneficiary {
        @InvocableVariable
        public String firstName;
        @InvocableVariable
        public String lastName;
        @InvocableVariable
        public String dob;
    }

    /**
     * @description       : This class represents the summary of premiums in the Quote Summary.
     * It includes total premium and currency code for Auto insurance.
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 22-08-2025
     * @last modified by  : Debmallya Pathak
     **/
    public class PremiumSummary {
        @InvocableVariable
        public Double standardPremium;
        @InvocableVariable
        public Double totalTax;
        @InvocableVariable
        public Double total;
    }
}