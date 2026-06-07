page 33066373 "Salary Structure Card"
{
    PageType = Card;
    SourceTable = "Salary Structure Header";
    ApplicationArea = All;
    Caption = 'Salary Structure';

    layout
    {
        area(content)
        {
            group(General)
            {
                field(Code; Rec.Code) { }
                field(Description; Rec.Description) { }
            }

            part(Lines; "Salary Structure Subpage")
            {
                SubPageLink = "Structure Code" = FIELD(Code);
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Refresh Employees")
            {
                Caption = 'Update EMP Pay Structure';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                Image = UpdateDescription;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PayStruct: Record "Employee Pay Structure";
                    PayrollManagementCU: Codeunit "Payroll Management CU";
                begin
                    if not Confirm('Update all employee pay structures for this structure?') then
                        exit;

                    PayStruct.SetRange("Structure Code", Rec.Code);

                    if PayStruct.FindSet() then
                        repeat
                            PayrollManagementCU.RefreshEmployee(PayStruct);
                        until PayStruct.Next() = 0;

                    Message('Employee pay structures updated.');
                end;
            }
        }
    }

}