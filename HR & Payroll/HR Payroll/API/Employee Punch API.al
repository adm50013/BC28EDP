page 33066413 "Employee Punch API"
{
    PageType = API;
    Caption = 'Employee Punch API';
    APIPublisher = 'edupack';
    APIGroup = 'hrpayroll';
    APIVersion = 'v2.0';
    EntityName = 'punch';
    EntitySetName = 'punchs';
    SourceTable = "Employee Punch";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Employee_No"; Rec."Employee No.")
                {
                    Caption = 'fieldCaption';

                }
                field("Punch_DateTime"; Rec."Punch DateTime") { }
                field("Device_SN"; Rec."Device SN") { }
            }
        }
    }
}