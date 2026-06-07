page 33066423 "Staturory Payment Subform"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Statutory Payment Line";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Payment No."; Rec."Payment No.")
                {

                }
                field("Employee No."; Rec."Employee No.") { }
                field(Name; Rec.Name) { }
                field("Payroll No."; Rec."Payroll No.") { }
                field("Statutory Type"; Rec."Statutory Type") { }
                field(Amount; Rec.Amount) { }
            }
        }

    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {

                trigger OnAction()
                begin

                end;
            }
        }
    }
}