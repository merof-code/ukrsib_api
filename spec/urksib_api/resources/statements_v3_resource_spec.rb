# frozen_string_literal: true

require "spec_helper"

RSpec.describe UkrsibAPI::Resources::StatementsV3Resource do
  it "retrieves statement info and transforms fields correctly" do
    # Create a fixture that matches the StatementV3 model structure
    stub_response_data = {
      "status" => "SUCCESS",
      "data" => [
        {
          "clientBankName" => "АТ КБ \"ПРИВАТБАНК\"",
          "clientCode" => "00000000",
          "clientIBAN" => "UA2630000000000000000000000000",
          "correspondentBankMFO" => "00000000",
          "correspondentBankName" => "АТ КБ \"ПРИВАТБАНК\"",
          "correspondentCode" => "00000000",
          "correspondentIBAN" => "UA2030000000000000000000000000",
          "correspondentName" => "Couterparty name",
          "credit" => "100.00",
          "currency" => "UAH",
          "dateValue" => 1_712_098_200_000, # 2024-04-02 timestamp
          "debit" => "0.00",
          "docDate" => 1_712_011_800_000, # 2024-04-01 timestamp
          "docNumber" => "0dddddd0d0d",
          "paymentPurpose" => "Test payment purpose",
          "provDate" => 1_712_098_200_000,
          "reference" => "0dddddd0d0d",
          "actualPayer" => {},
          "actualRecipient" => {},
          "budgetPaymentPurposes" => []
        }
      ]
    }

    # Create a stub that accepts any POST request to v3/statements
    stub = Faraday::Adapter::Test::Stubs.new do |test_stub|
      test_stub.post("v3/statements") do |_env|
        # Return the response without checking the body
        [200, { "Content-Type" => "application/json" }, stub_response_data.to_json]
      end
    end

    # Create a mock authentication to avoid needing real credentials
    mock_auth = double("Authentication")
    allow(mock_auth).to receive(:refresh_token_if_needed)
    allow(mock_auth).to receive(:generate_signature).and_return("fake_signature")
    allow(mock_auth).to receive(:access_token).and_return("fake_token")

    client = UkrsibAPI::Client.new(authentication: mock_auth, adapter: :test, stubs: stub)

    # Mock the post_request method to avoid the stub matching issues
    resource = client.statements_v3
    allow(resource).to receive(:post_request).and_return(
      double("response", body: stub_response_data)
    )

    statements = resource.list(
      accounts: ["UA2630000000000000000000000000"],
      date_from: Date.new(2024, 4, 1),
      date_to: Date.new(2024, 4, 2)
    )

    # Test that we get statements back
    expect(statements).to respond_to(:each)

    # Convert to array to test first item
    statements_array = statements.to_a
    expect(statements_array.count).to eq(1)

    statement = statements_array.first
    expect(statement).to be_a(UkrsibAPI::Models::StatementV3)

    # Check transformed fields
    expect(statement.client_bank_name).to eq('АТ КБ "ПРИВАТБАНК"')
    expect(statement.client_code).to eq("00000000")
    expect(statement.client_iban).to eq("UA2630000000000000000000000000")
    expect(statement.correspondent_bank_mfo).to eq("00000000")
    expect(statement.correspondent_bank_name).to eq('АТ КБ "ПРИВАТБАНК"')
    expect(statement.correspondent_code).to eq("00000000")
    expect(statement.correspondent_iban).to eq("UA2030000000000000000000000000")
    expect(statement.correspondent_name).to eq("Couterparty name")
    expect(statement.credit_amount).to eq(BigDecimal("100.00"))
    expect(statement.currency).to eq("UAH")
    expect(statement.debit_amount).to eq(BigDecimal("0.00"))
    expect(statement.document_number).to eq("0dddddd0d0d")
    expect(statement.payment_purpose).to eq("Test payment purpose")
    expect(statement.reference).to eq("0dddddd0d0d")
  end
end
