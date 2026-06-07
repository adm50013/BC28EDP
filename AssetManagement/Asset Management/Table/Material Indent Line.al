table 33066120 "Material Indent Line"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            TableRelation = "Material Indent Header"."No.";
        }

        field(2; "Line No."; Integer) { AutoIncrement = true; }

        field(3; "Item No."; Code[20])
        {
            TableRelation = Item."No.";
            trigger OnValidate()
            var
                Item: Record Item;

            begin
                if Item.get("Item No.") then
                    Description := Item.Description;

            end;
        }

        field(4; "Description"; Text[100])
        {

        }

        field(5; "Quantity"; Decimal)
        {

        }

        field(6; "Available Quantity"; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = Sum("Item Ledger Entry".Quantity WHERE("Item No." = FIELD("Item No.")));

        }

        field(7; "Issued Quantity"; Decimal) { }

        field(8; "Remaining Quantity"; Decimal)
        {
            Editable = false;
        }

        field(9; "Shortage Quantity"; Decimal)
        {
            Editable = false;
        }

        field(10; "Issue Status"; Option)
        {
            OptionMembers = Pending,Partial,Completed;
        }
        field(15; "Fixed Asset"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Item."Is Asset" where("No." = field("Item No.")));
        }
        field(50; "Item Type"; Option)
        {
            OptionMembers = Consumable,Asset;
        }
        field(51; "FA No."; Code[20])
        {
            TableRelation = "Fixed Asset"."No.";
        }

        field(52; "Asset Created"; Boolean) { }

        field(53; "Assigned To"; Code[20])
        {
            TableRelation = Employee."No.";
        }
        field(60; "Specification"; text[250]) { }
    }

    keys
    {
        key(PK; "Document No.", "Line No.") { Clustered = true; }
    }
}