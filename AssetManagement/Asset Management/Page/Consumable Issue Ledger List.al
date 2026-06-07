page 33066119 "Consumable Issue Ledger List"
{
    PageType = List;
    SourceTable = "Consumable Issue Ledger";
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Consumable Issue Ledger';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Posting Date"; Rec."Posting Date") { }
                field("Document No."; Rec."Document No.") { }

                field("Item No."; Rec."Item No.") { }
                field(Description; Rec.Description) { }
                field(Quantity; Rec.Quantity) { }

                field("Issued To"; Rec."Issued To") { }
                field(Name; Rec.Name) { }
                field(Department; Rec.Department) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action("View Item")
            {
                Caption = 'Item Card';
                Image = Item;
                trigger OnAction()
                var
                    Item: Record Item;
                begin
                    if Item.Get(Rec."Item No.") then
                        Page.Run(Page::"Item Card", Item);
                end;
            }

            action("View Employee")
            {
                Caption = 'Employee Card';
                Image = Employee;
                trigger OnAction()
                var
                    Employee: Record Employee;
                begin
                    if Employee.Get(Rec."Issued To") then
                        Page.Run(Page::"Employee Card", Employee);
                end;
            }
        }
    }
}