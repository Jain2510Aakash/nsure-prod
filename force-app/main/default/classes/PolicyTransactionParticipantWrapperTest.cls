@isTest
public class PolicyTransactionParticipantWrapperTest {

    @isTest
    static void testWrapperInitialization() {
        // Create an instance of the outer wrapper
        PolicyTransactionParticipantWrapper wrapper = new PolicyTransactionParticipantWrapper();
        wrapper.PolId = 1001;

        // Create some client wrappers
        PolicyTransactionParticipantWrapper.ClientWrapper client1 = new PolicyTransactionParticipantWrapper.ClientWrapper();
        client1.Id = '1';
        client1.ClientName = 'John Doe';
        client1.ParentId = 'P001';
        client1.ClientId = 'C001';

        PolicyTransactionParticipantWrapper.ClientWrapper client2 = new PolicyTransactionParticipantWrapper.ClientWrapper();
        client2.Id = '2';
        client2.ClientName = 'Jane Smith';
        client2.ParentId = 'P002';
        client2.ClientId = 'C002';

        // Assign to the wrapper's Clients list
        wrapper.Clients = new List<PolicyTransactionParticipantWrapper.ClientWrapper>{ client1, client2 };

        // Simple system asserts
        System.assertEquals(1001, wrapper.PolId);
        System.assertEquals(2, wrapper.Clients.size());
        System.assertEquals('John Doe', wrapper.Clients[0].ClientName);
    }
}