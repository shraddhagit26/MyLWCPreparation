public with sharing class PropertySearchService {

    // Wrapper class for Einstein Bot input
    public class PropertyInput {
        @AuraEnabled public String location;
        @AuraEnabled public Decimal budget;
        @AuraEnabled public String type;
        @AuraEnabled public Integer bedrooms;
        @AuraEnabled public Decimal minArea;
        @AuraEnabled public String status;
    }

    // (Optional) Structured result method (can be used later if needed)
    public class PropertyResult {
        @AuraEnabled public String name;
        @AuraEnabled public Decimal price;
        @AuraEnabled public String location;
        @AuraEnabled public String type;
        @AuraEnabled public Integer bedrooms;
        @AuraEnabled public Decimal area;
        @AuraEnabled public String status;
    }

    // ⭐ MAIN METHOD USED IN EINSTEIN BOT
    @AuraEnabled
    public static String searchPropertiesAsText(PropertyInput input) {

        // Debug logs (optional but useful)
        System.debug('Input Location: ' + input.location);
        System.debug('Input Budget: ' + input.budget);
        System.debug('Input Type: ' + input.type);

        List<Property__c> properties = [
            SELECT Name, Price__c, Location__c, Property_Type__c,
                   Bedrooms__c, Area__c, Status__c
            FROM Property__c
            WHERE Location__c LIKE :('%' + input.location + '%')
            AND Price__c <= :input.budget
            AND Property_Type__c = :input.type
            AND Bedrooms__c >= :input.bedrooms
            AND Area__c >= :input.minArea
            AND Status__c = :input.status
            ORDER BY Price__c ASC
            LIMIT 5
        ];

        System.debug('Properties Found: ' + properties.size());

        if (properties.isEmpty()) {
            return 'No properties found matching your criteria.';
        }

        String response = 'Here are top matching properties:\n\n';
        Integer i = 1;

        for (Property__c p : properties) {
            response += i + '. ' + p.Name +
                        ' | ₹' + p.Price__c +
                        ' | ' + p.Location__c +
                        ' | ' + p.Property_Type__c +
                        ' | ' + p.Bedrooms__c + ' BHK' +
                        ' | ' + p.Area__c + ' sqft' +
                        ' | ' + p.Status__c + '\n';
            i++;
        }

        return response;
    }
}