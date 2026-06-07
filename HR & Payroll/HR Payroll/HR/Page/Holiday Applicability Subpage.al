page 33066365 "Holiday Applicability Subpage"
{
    PageType = ListPart;
    SourceTable = "Holiday Applicability";
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Applies To"; Rec."Applies To") { }
                field("Reference Code"; Rec."Reference Code")
                {
                    // trigger OnLookup(var Text: Text): Boolean
                    // begin
                    //     case Rec."Applies To" of

                    //         Rec."Applies To"::Employee:
                    //             exit(LookupEmployee());

                    //         // Rec."Applies To"::EmployeeGroup:
                    //         //     exit(LookupEmployeeGroup());

                    //         // Rec."Applies To"::Department:
                    //         //     exit(LookupDepartment());

                    //         // Rec."Applies To"::Designation:
                    //         //     exit(LookupDesignation());

                    //         Rec."Applies To"::All:
                    //             begin
                    //                 Rec."Reference Code" := '';
                    //                 exit(true);
                    //             end;
                    //     end;
                    // end;
                }
            }
        }
    }
    local procedure LookupEmployee(): Boolean
    var
        Employee: Record Employee;
    begin
        if Page.RunModal(Page::"Employee List", Employee) = Action::LookupOK then begin
            Rec."Reference Code" := Employee."No.";
            exit(true);
        end;

        exit(false);
    end;

    // local procedure LookupEmployeeGroup(): Boolean
    // var
    //     EmpGroup: Record "Employee Group";
    // begin
    //     if Page.RunModal(Page::"Employee Group List", EmpGroup) = Action::LookupOK then begin
    //         Rec."Reference Code" := EmpGroup."Code";
    //         exit(true);
    //     end;

    //     exit(false);
    // end;

    // local procedure LookupDepartment(): Boolean
    // var
    //     Dept: Record Department;
    // begin
    //     if Page.RunModal(Page::"Department List", Dept) = Action::LookupOK then begin
    //         Rec."Reference Code" := Dept."Code";
    //         exit(true);
    //     end;

    //     exit(false);
    // end;
}