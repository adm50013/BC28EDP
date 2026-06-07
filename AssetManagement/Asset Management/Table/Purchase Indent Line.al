table 33066125 "Purchase Indent Line"
{
    fields
    {
        field(1; "Document No."; Code[20]) { }

        field(2; "Line No."; Integer) { }

        field(3; "Item No."; Code[20])
        {
            TableRelation = Item."No.";
            trigger OnValidate()
            var
                Item: Record Item;
            begin
                if Item.Get("Item No.") then
                    Description := Item.Description;
            end;
        }

        field(4; "Quantity"; Decimal) { }

        field(5; "Indent No."; Code[20]) { }

        field(6; "Indent Line No."; Integer) { }
        field(7; Description; Text[100])
        {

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