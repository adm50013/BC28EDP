page 33066379 "Employee Pay Structure List"
{
    PageType = List;
    SourceTable = "Employee Pay Structure";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Employee Pay Structure Card";
    Caption = 'Employee Pay Structures';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Employee No."; Rec."Employee No.") { }
                field(Name; Rec.Name) { }
                field("Effective Date"; Rec."Effective Date") { }
                field("Structure Code"; Rec."Structure Code") { }
                field("Active"; Rec."Active") { }
            }
        }
    }
}