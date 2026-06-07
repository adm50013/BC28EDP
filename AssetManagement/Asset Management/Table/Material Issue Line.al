table 33066122 "Material Issue Line"
{
    fields
    {
        field(1; "Document No."; Code[20])
        {
            TableRelation = "Material Issue Header"."No.";
        }

        field(2; "Line No."; Integer) { }

        field(3; "Item No."; Code[20])
        {
            TableRelation = Item."No.";
        }

        field(4; "Quantity"; Decimal) { }

        field(5; "Indent No."; Code[20]) { }

        field(6; "Indent Line No."; Integer) { }
        field(7; Description; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Item.Description where("No." = field("Item No.")));
        }
        field(15; "Fixed Asset"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Item."Is Asset" where("No." = field("Item No.")));
        }
        field(60; "Specification"; text[250]) { }
    }

    keys
    {
        key(PK; "Document No.", "Line No.") { Clustered = true; }
    }
}