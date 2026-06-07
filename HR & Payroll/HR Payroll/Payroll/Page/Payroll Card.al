page 33066363 "Payroll Card"
{
    PageType = Card;
    SourceTable = "Payroll Header";
    ApplicationArea = All;
    // DelayedInsert = true;


    layout
    {
        area(content)
        {
            group(General)
            {
                field("Payroll No."; Rec."Payroll No.")
                {
                    //  Editable = IsEditable;
                    Editable = false;
                }
                field("Salary Cycle Code"; Rec."Salary Cycle Code") { Editable = IsEditable; }
                field("Payroll Start Date"; Rec."Payroll Start Date") { Editable = false; }
                field("Payroll End Date"; Rec."Payroll End Date") { Editable = false; }
                field(Month; Rec.Month) { Editable = false; }
                field(Year; Rec.Year) { Editable = false; }
                field("Posting Date"; Rec."Posting Date") { Editable = false; }
                field(Status; Rec.Status) { Editable = false; StyleExpr = StatusStyle; }


            }

            part(Lines; "Payroll Subpage")
            {
                SubPageLink = "Payroll No." = field("Payroll No.");
                //Editable = IsEditable;
                Editable = Rec.Status <> Rec.Status::Posted;

            }
        }
    }

    actions
    {
        area(processing)
        {
            action("Get Employees")
            {
                Caption = 'Get Employees';
                ApplicationArea = All;
                Image = GetLines;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    PayrollMgt: Codeunit "Payroll Management CU";
                begin
                    if Rec.Status = Rec.Status::Posted then
                        Error('The Document already Posted, you can not Get employee now');
                    PayrollMgt.InsertEmployeesToPayroll(Rec);
                    CurrPage.Update();
                end;
            }
            action("Process Attendance")
            {
                Promoted = true;
                PromotedCategory = Process;
                Image = ApplyTemplate;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    AttendanceEnginCU: Codeunit "Attendance Engine";
                begin
                    AttendanceEnginCU.GenerateAttendance(rec."Payroll Start Date", Rec."Payroll End Date");
                end;

            }
            action("Process Payroll")
            {
                Promoted = true;
                PromotedCategory = Process;
                Image = Calculate;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    PayrollMgt: Codeunit "Payroll Management CU";
                begin
                    PayrollMgt.ProcessPayroll(Rec);
                    Message('Payroll Processed Successfully');
                end;
            }

            action("Post Payroll")
            {
                Caption = 'Post';
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status <> Rec.Status::Posted;
                trigger OnAction()
                var
                    // PayrollMgt: Codeunit "Payroll Management CU";
                    PayrollPostingCU: Codeunit "Payroll Posting";
                begin
                    PayrollPostingCU.PostPayroll(Rec);
                    CurrPage.Update();
                end;
            }
            action(NavigateEntries)
            {
                Caption = 'Navigate';
                ApplicationArea = All;
                Image = Navigate;

                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    ShowPayrollEntries(Rec);
                end;
            }

        }

    }

    var
        IsEditable: Boolean;

    var
        StatusStyle: Text;



    trigger OnAfterGetRecord()
    begin
        SetEditableState();

        if Rec.Status = Rec.Status::Posted then
            StatusStyle := 'Favorable'   // ✅ Green
        else
            StatusStyle := 'Unfavorable'; // ❌ Red

    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        IsEditable := true;

    end;



    local procedure SetEditableState()
    begin
        // Allow new record
        if Rec."Payroll No." = '' then begin
            IsEditable := true;
            exit;
        end;

        // Lock only when posted
        IsEditable := Rec.Status <> Rec.Status::Posted;
    end;


    local procedure ShowPayrollEntries(PayrollHeader: Record "Payroll Header")
    var
        Register: Record "Payroll Posting Register";
    begin
        Register.SetRange("Payroll No.", PayrollHeader."Payroll No.");

        if not Register.FindLast() then
            Error('No posted entries found for this payroll.');

        OpenNavigationPage(Register);
    end;

    local procedure OpenNavigationPage(Register: Record "Payroll Posting Register")
    var
        Choice: Integer;
    begin
        Choice := Dialog.StrMenu(
            'G/L Entries,Employee Ledger Entries',
            1);

        case Choice of
            1:
                ShowGLEntries(Register);

            2:
                ShowEmployeeEntries(Register);
        end;
    end;

    local procedure ShowGLEntries(Register: Record "Payroll Posting Register")
    var
        GLEntry: Record "G/L Entry";
    begin
        GLEntry.SetRange("Entry No.",
            Register."G/L Entry From",
            Register."G/L Entry To");

        PAGE.Run(PAGE::"General Ledger Entries", GLEntry);
    end;

    local procedure ShowEmployeeEntries(Register: Record "Payroll Posting Register")
    var
        EmpEntry: Record "Employee Ledger Entry";
    begin
        EmpEntry.SetRange("Entry No.",
            Register."Employee Entry From",
            Register."Employee Entry To");

        PAGE.Run(PAGE::"Employee Ledger Entries", EmpEntry);
    end;
}