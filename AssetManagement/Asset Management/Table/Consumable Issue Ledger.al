table 33066117 "Consumable Issue Ledger"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Item No."; Code[20]) { TableRelation = Item; }
        field(3; Description; Text[100]) { }
        field(4; Quantity; Decimal) { }

        field(5; "Issued To"; Code[20])
        {
            TableRelation = Employee;
        }

        field(6; Department; Code[20]) { }

        field(7; "Posting Date"; Date) { }
        field(8; "Document No."; Code[20]) { }
        field(10; "Name"; Text[250])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."Search Name" where("No." = field("Issued To")));
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}