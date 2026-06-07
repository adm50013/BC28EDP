
codeunit 33066115 "Material Issue Posting Mgt"
{
    procedure PostIssue(var IssueHeader: Record "Material Issue Header")
    var
        IssueLine: Record "Material Issue Line";
    begin
        ValidateIssueHeader(IssueHeader);

        IssueLine.SetRange("Document No.", IssueHeader."No.");
        if not IssueLine.FindSet() then
            Error('No lines to post.');

        repeat
            ProcessLine(IssueHeader, IssueLine);
        until IssueLine.Next() = 0;

        // 🔥 Post FA acquisition (Gen. Journal)
        PostGenJournal(IssueHeader."No.");

        IssueHeader.Status := IssueHeader.Status::Posted;
        IssueHeader.Modify();

        Message('Material Issue %1 posted successfully.', IssueHeader."No.");
    end;

    // =========================
    // 🔹 HEADER VALIDATION
    // =========================
    local procedure ValidateIssueHeader(IssueHeader: Record "Material Issue Header")
    begin
        if IssueHeader.Status = IssueHeader.Status::Posted then
            Error('Document already posted.');

        IssueHeader.TestField("Department Code");
        IssueHeader.TestField("Issue Date");
        IssueHeader.TestField("Issued To");
        //    IssueHeader.TestField("Location Code");
    end;

    // =========================
    // 🔹 LINE DISPATCH
    // =========================
    local procedure ProcessLine(
        IssueHeader: Record "Material Issue Header";
        IssueLine: Record "Material Issue Line")
    var
        Item: Record Item;
    begin
        if not Item.Get(IssueLine."Item No.") then
            Error('Item %1 not found.', IssueLine."Item No.");

        if Item."Is Asset" then begin
            PreCheckAssetLine(IssueHeader, IssueLine, Item);
            ProcessAssetLine(IssueHeader, IssueLine, Item);
        end

        else
            ProcessConsumable(IssueHeader, IssueLine, Item);

        UpdateIndentLine(IssueLine);
    end;

    local procedure PreCheckAssetLine(
        IssueHeader: Record "Material Issue Header";
        IssueLine: Record "Material Issue Line";
        Item: Record Item)
    var
        MaterialSetup: Record "Material Setup";
    begin
        MaterialSetup.Get();

        // 🔹 Check stock
        GetAvailableLocation(Item."No.", IssueLine.Quantity);

        // 🔹 Check FA setup
        Item.TestField("FA Posting Group");
        Item.TestField("Default Depreciation Book");

        // 🔹 Check dimension
        if IssueHeader."Department Code" = '' then
            Error('Department missing');

        // 🔹 Check clearing account
        MaterialSetup.TestField("FA Clearing Account");
    end;
    // =========================
    // 🔹 ASSET FLOW (CORRECT)
    // =========================
    local procedure ProcessAssetLine(
        IssueHeader: Record "Material Issue Header";
        IssueLine: Record "Material Issue Line";
        Item: Record Item)
    var
        FANo: Code[20];
        i: Integer;
        MaterialSetup: Record "Material Setup";
        AssetLifecycleMgt: Codeunit "Asset Lifecycle Mgt";
    begin
        MaterialSetup.Get();
        MaterialSetup.TestField("FA Clearing Account");

        Item.TestField("FA Posting Group");
        Item.TestField("Default Depreciation Book");

        // 🔥 STEP 1: REMOVE INVENTORY (NEGATIVE ADJUSTMENT)
        PostInventoryNegativeAdjmt(
            IssueHeader,
            Item,
            IssueLine.Quantity
        );

        // 🔥 STEP 2: CREATE FIXED ASSETS + FA ACQUISITION
        for i := 1 to IssueLine.Quantity do begin

            FANo := CreateFixedAsset(Item, IssueHeader);

            CreateFADepreciationBook(
                FANo,
                Item."Default Depreciation Book",
                IssueHeader."Issue Date"
            );

            CreateFAAcquisitionGenJournal(
                FANo,
                Item."Default Depreciation Book",
                Item."Unit Cost",
                IssueHeader."Issue Date",
                IssueHeader."No.",
                MaterialSetup."FA Clearing Account"
            );

            AssetLifecycleMgt.CreateAssetAssignmentFromIssue(
                FANo,
                IssueHeader."Issued To",
                IssueHeader."Department Code",
                IssueLine
            );
        end;
    end;

    // =========================
    // 🔹 CONSUMABLE FLOW
    // =========================
    local procedure ProcessConsumable(
        IssueHeader: Record "Material Issue Header";
        IssueLine: Record "Material Issue Line";
        Item: Record Item)
    begin
        PostItemConsumption(IssueHeader, Item, IssueLine.Quantity);
        InsertConsumableLedger(IssueHeader, IssueLine, Item);
    end;

    // =========================
    // 🔹 INVENTORY NEGATIVE ADJUSTMENT
    // =========================
    local procedure PostInventoryNegativeAdjmt(
        IssueHeader: Record "Material Issue Header";
        Item: Record Item;
        Quantity: Integer)
    var
        ItemJnlLine: Record "Item Journal Line";
        MaterialSetup: Record "Material Setup";
    begin
        MaterialSetup.Get();
        MaterialSetup.TestField("Item Journal Template");
        MaterialSetup.TestField("Item Journal Batch");

        ItemJnlLine.Init();
        ItemJnlLine.Validate("Journal Template Name", MaterialSetup."Item Journal Template");
        ItemJnlLine.Validate("Journal Batch Name", MaterialSetup."Item Journal Batch");

        ItemJnlLine.Validate("Posting Date", IssueHeader."Issue Date");
        ItemJnlLine.Validate("Document No.", IssueHeader."No.");
        ItemJnlLine.Validate("Item No.", Item."No.");
        ItemJnlLine.Validate("Entry Type", ItemJnlLine."Entry Type"::"Negative Adjmt.");
        ItemJnlLine.Validate(Quantity, Quantity);
        // ItemJnlLine.Validate("Location Code", IssueHeader."Location Code");
        ItemJnlLine.Validate("Location Code", GetAvailableLocation(Item."No.", Quantity));

        ItemJnlLine.Insert(true);
        Codeunit.Run(Codeunit::"Item Jnl.-Post", ItemJnlLine);
    end;

    local procedure GetAvailableLocation(ItemNo: Code[20]; RequiredQty: Integer): Code[20]
    var
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        ItemLedgEntry.SetRange("Item No.", ItemNo);
        ItemLedgEntry.SetFilter("Remaining Quantity", '>0');

        if ItemLedgEntry.FindSet() then
            repeat
                if ItemLedgEntry."Remaining Quantity" >= RequiredQty then begin
                    //  Message('Using Location: %1', ItemLedgEntry."Location Code"); // debug
                    exit(ItemLedgEntry."Location Code");
                end;
            until ItemLedgEntry.Next() = 0;

        Error('No stock available for Item %1', ItemNo);
    end;
    // =========================
    // 🔹 FA ACQUISITION (GEN. JOURNAL)
    // =========================
    local procedure CreateFAAcquisitionGenJournal(
        FANo: Code[20];
        DepBookCode: Code[20];
        Amount: Decimal;
        PostingDate: Date;
        DocNo: Code[20];
        FAClearingAccount: Code[20])
    var
        GenJnlLine: Record "Gen. Journal Line";
        MaterialSetup: Record "Material Setup";
        LineNo: Integer;
    begin
        MaterialSetup.Get();

        GenJnlLine.SetRange("Journal Template Name", MaterialSetup."Gen Journal Template");
        GenJnlLine.SetRange("Journal Batch Name", MaterialSetup."Gen Journal Batch");

        if GenJnlLine.FindLast() then
            LineNo := GenJnlLine."Line No." + 10000
        else
            LineNo := 10000;

        GenJnlLine.Init();
        GenJnlLine.Validate("Journal Template Name", MaterialSetup."Gen Journal Template");
        GenJnlLine.Validate("Journal Batch Name", MaterialSetup."Gen Journal Batch");
        GenJnlLine."Line No." := LineNo;

        GenJnlLine.Validate("Account Type", GenJnlLine."Account Type"::"Fixed Asset");
        GenJnlLine.Validate("Account No.", FANo);
        GenJnlLine.Validate("FA Posting Type", GenJnlLine."FA Posting Type"::"Acquisition Cost");
        GenJnlLine.Validate("Depreciation Book Code", DepBookCode);
        GenJnlLine.Validate("Posting Date", PostingDate);
        GenJnlLine.Validate("Document No.", DocNo);
        GenJnlLine.Validate("Amount", Amount);

        GenJnlLine.Validate("Bal. Account Type", GenJnlLine."Bal. Account Type"::"G/L Account");
        GenJnlLine.Validate("Bal. Account No.", FAClearingAccount);

        GenJnlLine.Insert(true);
    end;

    // =========================
    // 🔹 POST & CLEAN GEN JOURNAL
    // =========================
    local procedure PostGenJournal(DocNo: Code[20])
    var
        GenJnlLine: Record "Gen. Journal Line";
        MaterialSetup: Record "Material Setup";
    begin
        MaterialSetup.Get();

        GenJnlLine.SetRange("Journal Template Name", MaterialSetup."Gen Journal Template");
        GenJnlLine.SetRange("Journal Batch Name", MaterialSetup."Gen Journal Batch");
        GenJnlLine.SetRange("Document No.", DocNo);

        if not GenJnlLine.FindFirst() then
            // Error('No Gen. Journal lines to post.');
            exit;

        Codeunit.Run(Codeunit::"Gen. Jnl.-Post", GenJnlLine);

        // 🔥 CLEAN UP
        GenJnlLine.DeleteAll();
    end;

    // =========================
    // 🔹 FIXED ASSET CREATION
    // =========================
    local procedure CreateFixedAsset(
        Item: Record Item;
        IssueHeader: Record "Material Issue Header"): Code[20]
    var
        FA: Record "Fixed Asset";
        FASetup: Record "FA Setup";
        NoSeriesMgt: Codeunit "No. Series";
        Dim: Record Dimension;
        DimValue: Record 349;
        DefaultDim: Record "Default Dimension";
    begin
        FASetup.Get();
        FASetup.TestField("Fixed Asset Nos.");

        FA.Init();
        FA."No." :=
            NoSeriesMgt.GetNextNo(
                FASetup."Fixed Asset Nos.",
                IssueHeader."Issue Date",
                true);

        FA.Description := Item.Description;
        FA.Validate("FA Class Code", Item."FA Class Code");
        FA.Validate("FA Subclass Code", Item."FA Subclass Code");
        FA.Validate("Location Code", IssueHeader."Location Code");
        FA.Validate("FA Posting Group", Item."FA Posting Group");
        FA.Validate("Responsible Employee", IssueHeader."Issued To");
        // FA.Validate("Global Dimension 1 Code", IssueHeader."Department Code");

        FA.Insert(true);
        // this is for dimention creation 
        // 👇 Call here
        SetFADimensionFromItem(FA."No.", Item);
        exit(FA."No.");
    end;

    // =========================
    // 🔹 FA DEPRECIATION BOOK
    // =========================
    local procedure SetFADimensionFromItem(FANo: Code[20]; Item: Record Item)
    var
        Dim: Record Dimension;
        DimValue: Record "Dimension Value";
        DefaultDim: Record "Default Dimension";
        DimCode: Code[20];
    begin
        DimCode := 'ITEMS'; // 🔥 single source of truth

        if Item."No." = '' then
            exit;

        // 🔹 STEP 1: Ensure Dimension exists
        if not Dim.Get(DimCode) then begin
            Dim.Init();
            Dim.Code := DimCode;
            Dim.Name := 'Items';
            Dim.Insert();
        end;

        // 🔹 STEP 2: Ensure Dimension Value exists
        if not DimValue.Get(DimCode, Item."No.") then begin
            DimValue.Init();
            DimValue."Dimension Code" := DimCode;
            DimValue.Code := Item."No.";
            DimValue.Name := Item.Description;
            DimValue.Insert();
        end;

        // 🔹 STEP 3: Insert / Update Default Dimension
        DefaultDim.Reset();
        DefaultDim.SetRange("Table ID", Database::"Fixed Asset");
        DefaultDim.SetRange("No.", FANo);
        DefaultDim.SetRange("Dimension Code", DimCode);

        if DefaultDim.FindFirst() then begin
            DefaultDim."Dimension Value Code" := Item."No.";
            DefaultDim.Modify();
        end else begin
            DefaultDim.Init();
            DefaultDim."Table ID" := Database::"Fixed Asset";
            DefaultDim."No." := FANo;
            DefaultDim."Dimension Code" := DimCode;
            DefaultDim."Dimension Value Code" := Item."No.";
            DefaultDim.Insert();
        end;
    end;

    local procedure CreateFADepreciationBook(
        FANo: Code[20];
        DepBookCode: Code[20];
        PostingDate: Date)
    var
        FADepBook: Record "FA Depreciation Book";
        FA: Record "Fixed Asset";
    begin
        if not FA.Get(FANo) then
            Error('Fixed Asset %1 not found.', FANo);

        FADepBook.Init();
        FADepBook.Validate("FA No.", FANo);
        FADepBook.Validate("Depreciation Book Code", DepBookCode);

        // 🔥 CRITICAL LINE (FIXES YOUR ERROR)
        FADepBook.Validate("FA Posting Group", FA."FA Posting Group");

        FADepBook.Validate("Acquisition Date", PostingDate);
        FADepBook.Validate("Depreciation Starting Date", PostingDate);
        FADepBook.Validate(
            "Depreciation Method",
            FADepBook."Depreciation Method"::"Straight-Line");
        FADepBook.Validate("No. of Depreciation Years", 5);

        FADepBook.Insert(true);
    end;

    // =========================
    // 🔹 OTHER HELPERS
    // =========================
    local procedure UpdateIndentLine(IssueLine: Record "Material Issue Line")
    var
        IndentLine: Record "Material Indent Line";
    begin
        if IssueLine."Indent No." = '' then
            exit;

        if not IndentLine.Get(IssueLine."Indent No.", IssueLine."Indent Line No.") then
            Error('Indent Line not found.');

        IndentLine."Issued Quantity" += IssueLine.Quantity;

        if IndentLine."Issued Quantity" >= IndentLine.Quantity then
            IndentLine."Issue Status" := IndentLine."Issue Status"::Completed
        else
            IndentLine."Issue Status" := IndentLine."Issue Status"::Partial;

        IndentLine.Modify();
        UpdateHeaderStatus(IssueLine."Indent No.");
    end;

    local procedure UpdateHeaderStatus(DocumentNo: Code[20])
    var
        IndentLine: Record "Material Indent Line";
        IndentHeader: Record "Material Indent Header";
        AllCompleted: Boolean;
    begin
        AllCompleted := true;

        // 🔹 Get all lines
        IndentLine.SetRange("Document No.", DocumentNo);

        if IndentLine.FindSet() then
            repeat
                if IndentLine."Issue Status" <> IndentLine."Issue Status"::Completed then begin
                    AllCompleted := false;
                    exit;
                end;
            until IndentLine.Next() = 0;

        // 🔹 Update header
        if IndentHeader.Get(DocumentNo) then begin
            if AllCompleted then begin
                IndentHeader.Status := IndentHeader.Status::Closed;
                IndentHeader.Modify();
            end;
        end;
    end;

    local procedure PostItemConsumption(
        IssueHeader: Record "Material Issue Header";
        Item: Record Item;
        Qty: Decimal)
    var
        ItemJnlLine: Record "Item Journal Line";
        MaterialSetup: Record "Material Setup";
    begin
        MaterialSetup.Get();

        ItemJnlLine.Init();
        ItemJnlLine.Validate("Journal Template Name", MaterialSetup."Item Journal Template");
        ItemJnlLine.Validate("Journal Batch Name", MaterialSetup."Item Journal Batch");
        ItemJnlLine.Validate("Posting Date", IssueHeader."Issue Date");
        ItemJnlLine.Validate("Document No.", IssueHeader."No.");
        ItemJnlLine.Validate("Item No.", Item."No.");
        ItemJnlLine.Validate(Quantity, -Qty);
        // ItemJnlLine.Validate("Location Code", IssueHeader."Location Code");    
        ItemJnlLine.Validate("Location Code", GetAvailableLocation(Item."No.", Qty));
        ItemJnlLine.Insert(true);
        Codeunit.Run(Codeunit::"Item Jnl.-Post", ItemJnlLine);
    end;

    local procedure InsertConsumableLedger(
        IssueHeader: Record "Material Issue Header";
        IssueLine: Record "Material Issue Line";
        Item: Record Item)
    var
        Ledger: Record "Consumable Issue Ledger";
    begin
        Ledger.Init();
        Ledger."Item No." := Item."No.";
        Ledger.Description := Item.Description;
        Ledger.Quantity := IssueLine.Quantity;
        Ledger."Issued To" := IssueHeader."Issued To";
        Ledger.Department := IssueHeader."Department Code";
        Ledger."Posting Date" := IssueHeader."Issue Date";
        Ledger."Document No." := IssueHeader."No.";
        Ledger.Insert();
    end;
}