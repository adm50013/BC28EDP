page 33066381 "Payroll Year List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Payroll Year";
    CardPageId = "Payroll Year Card";
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Year Code"; Rec."Year Code")
                {

                }
                field("Year Start Date"; Rec."Year Start Date")
                { }
                field("Year End Date"; Rec."Year End Date") { }
            }
        }
        area(Factboxes)
        {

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