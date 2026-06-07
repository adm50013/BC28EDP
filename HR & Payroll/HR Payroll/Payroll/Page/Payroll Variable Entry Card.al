page 33066417 "Payroll Variable Entry Card"
{
    PageType = Document;
    SourceTable = "Payroll Variable Entry";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Salary Cycle Code"; Rec."Salary Cycle Code")
                {
                    Editable = Rec.Status = Rec.Status::Open;
                }
                field("Componant Code"; Rec."Componant Code") { Editable = Rec.Status = Rec.Status::Open; }
                field(Description; Rec.Description) { Editable = Rec.Status = Rec.Status::Open; }
                field(Month; Rec.Month)
                {
                    Editable = false;
                }
                field(Year; Rec.Year)
                {
                    Editable = false;
                }
                field("Payroll Start Date"; Rec."Payroll Start Date")
                {
                    Editable = false;
                }
                field("Payroll End Date"; Rec."Payroll End Date")
                {
                    Editable = false;
                }
                field(Status; Rec.Status)
                {
                    Editable = false;
                    StyleExpr = StatusStyle;
                }
            }

            part(Lines; "Payroll Variable Entry Subform")
            {
                ApplicationArea = All;
                SubPageLink = Code = FIELD("Salary Cycle Code"), "Componant Code" = field("Componant Code");
                editable = Rec.Status = Rec.Status::Open;
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Get Employees")
            {
                Caption = 'Get Employees';
                ApplicationArea = All;
                Image = GetLines;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::Open;
                trigger OnAction()
                var
                    Employee: Record Employee;
                    PayrollVariableEntryLine: Record "Payroll Variable Entry Line";
                begin

                    if Rec.Status <> Rec.Status::Open then
                        Error('You can only copy entries when the document is Open.');

                    PayrollVariableEntryLine.Reset();
                    PayrollVariableEntryLine.SetRange(Code, Rec."Salary Cycle Code");
                    PayrollVariableEntryLine.SetRange("Componant Code", Rec."Componant Code");

                    if PayrollVariableEntryLine.FindFirst() then begin

                        if not Confirm(
                            'Employee records already exist. Do you want to delete existing records and regenerate?',
                            false)
                        then
                            exit;

                        PayrollVariableEntryLine.DeleteAll();
                    end;

                    Employee.Reset();
                    Employee.SetRange(Status, Employee.Status::Active);

                    if Employee.FindSet() then
                        repeat
                            PayrollVariableEntryLine.Init();
                            PayrollVariableEntryLine.Code := Rec."Salary Cycle Code";
                            PayrollVariableEntryLine."Componant Code" := Rec."Componant Code";
                            PayrollVariableEntryLine."Employee No." := Employee."No.";
                            PayrollVariableEntryLine.Insert(true);
                        until Employee.Next() = 0;

                    Message('Employee records generated successfully.');
                end;
            }
            action("Copy Entries")
            {
                Caption = 'Copy Entries';
                Image = CopyDocument;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::Open;
                trigger OnAction()
                var
                    CopyVariableEntries: Report "Copy Variable Entries";
                begin

                    if Rec.Status <> Rec.Status::Open then
                        Error('You can only copy entries when the document is Open.');

                    CopyVariableEntries.SetTargetDocument(
                        Rec."Salary Cycle Code",
                        Rec."Componant Code");

                    CopyVariableEntries.RunModal();
                end;
            }
            action(Post)
            {
                Image = Post;
                Promoted = true;
                PromotedCategory = Process;
                //Visible = Rec.Status::Open = Rec.Status::Open;
                Enabled = Rec.Status = Rec.Status::Open;
                trigger OnAction()
                var
                    EmployeePayStructureLine: Record "Employee Pay Structure Line";
                    PayrollVariableEntryLine: Record "Payroll Variable Entry Line";
                    VariableLedger: Record "Payroll Variable Ledger Entry";
                    VariableLedger1: Record "Payroll Variable Ledger Entry";
                    SalaryComponent: Record "Salary Component";
                begin
                    if not Confirm('Do you want to post this payroll variable entry? This action cannot be undone.', false) then
                        exit;
                    Rec.TestField("Componant Code");

                    if Rec.Status <> Rec.Status::Open then
                        Error('Document is already posted.');

                    PayrollVariableEntryLine.Reset();
                    PayrollVariableEntryLine.SetRange(Code, Rec."Salary Cycle Code");
                    PayrollVariableEntryLine.SetRange("Componant Code", Rec."Componant Code");

                    if PayrollVariableEntryLine.FindSet() then
                        repeat
                            EmployeePayStructureLine.Reset();
                            EmployeePayStructureLine.SetRange("Employee No.", PayrollVariableEntryLine."Employee No.");
                            EmployeePayStructureLine.SetRange("Component Code", Rec."Componant Code");
                            EmployeePayStructureLine.SetFilter("Effective Date", '<=%1', rec."Payroll End Date");
                            if not EmployeePayStructureLine.FindLast() then
                                Error(
                                    'Component %1 is not assigned to Employee %2.',
                                    Rec."Componant Code",
                                    PayrollVariableEntryLine."Employee No.");
                            if not SalaryComponent.Get(Rec."Componant Code") then
                                Error('Component %1 not found.', Rec."Componant Code");
                            // Avoid Duplicate Posting
                            VariableLedger1.Reset();
                            VariableLedger1.SetRange("Salary Cycle Code", Rec."Salary Cycle Code");
                            VariableLedger1.SetRange("Employee No.", PayrollVariableEntryLine."Employee No.");
                            VariableLedger1.SetRange("Component Code", Rec."Componant Code");

                            if VariableLedger1.FindFirst() then
                                Error(
                                    'Variable Entry already posted for Employee %1 and Component %2.',
                                    PayrollVariableEntryLine."Employee No.",
                                    Rec."Componant Code");
                            Clear(VariableLedger);
                            VariableLedger.Init();

                            VariableLedger."Salary Cycle Code" := Rec."Salary Cycle Code";
                            VariableLedger."Employee No." := PayrollVariableEntryLine."Employee No.";
                            VariableLedger."Component Code" := Rec."Componant Code";
                            VariableLedger.Amount := PayrollVariableEntryLine.Amount;
                            VariableLedger."Posting Date" := Today;
                            VariableLedger."Document No." := Rec."Salary Cycle Code";
                            VariableLedger.Month := Rec.Month;
                            VariableLedger.Year := Rec.Year;
                            VariableLedger.Description := Rec.Description;
                            VariableLedger.Type := SalaryComponent.Type;

                            VariableLedger.Insert(true);


                        until PayrollVariableEntryLine.Next() = 0;

                    Rec.Status := Rec.Status::Posted;
                    Rec."Posting Date" := Today;
                    Rec.Modify(true);

                    Message('Payroll Variable Entry posted successfully.');
                end;
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        if Rec.Status = Rec.Status::Posted then
            StatusStyle := 'Favorable'   // ✅ Green
        else
            StatusStyle := 'Unfavorable'; // ❌ Red
    end;

}