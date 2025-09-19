<!--
SPDX-FileCopyrightText: 2024 - 2025 Ali Sajid Imami

SPDX-License-Identifier: Apache-2.0
SPDX-License-Identifier: MIT
-->

# aLINCS Database Schema

This directory contains the SQLite database files for the aLINCS project, which stores L1000 gene expression signature data from the LINCS project.

## Database Files

- `lincs_signatures.db` - The main SQLite database file containing all the LINCS signature data

## Schema Overview

The database is structured to efficiently store and query large-scale gene expression signature data. It consists of core data tables and lookup tables that normalize common values.

**Entity Relationship Diagram:**

```mermaid
erDiagram
    GeneMetadata {
        integer ID PK
        text HGNCID
        text EnsemblID
        integer EntrezID
        text CanonicalSymbol UK
        text CanonicalDescription
        text Chromosome
        text ChromosomeLocation
    }

    GeneIdentifiers {
        integer ID PK
        integer CanonicalID FK
        text Symbol
        text Description
    }

    SignatureMetadata {
        integer ID PK
        text iLINCSID UK
        text CellLine
        integer TimePointInfoID FK
        boolean Exemplar
        integer ConcentrationInfoID FK
        text EntityName
        integer EntityTypeID FK
    }

    SignatureData {
        integer ID PK
        integer SignatureID FK
        integer CanonicalGeneID FK
        real ExpressionValue
        real ExpressionSignificance
    }

    EntityTypeLookup {
        integer ID PK
        text Type UK
        text TypeCode UK
    }

    TimePointInfoLookup {
        integer ID PK
        integer TimePointValue
        text TimePointUnit UK
    }

    ConcentrationInfoLookup {
        integer ID PK
        real ConcentrationValue
        text ConcentrationUnit
        real StandardConcentrationValue
        text StandardConcentrationUnit
    }

    %% Core relationships
    GeneMetadata ||--o{ GeneIdentifiers : "CanonicalID"
    GeneMetadata ||--o{ SignatureData : "CanonicalGeneID"
    SignatureMetadata ||--o{ SignatureData : "SignatureID"

    %% Lookup table relationships
    EntityTypeLookup ||--o{ SignatureMetadata : "EntityTypeID"
    TimePointInfoLookup ||--o{ SignatureMetadata : "TimePointInfoID"
    ConcentrationInfoLookup ||--o{ SignatureMetadata : "ConcentrationInfoID"
```

### Core Data Tables

#### GeneMetadata

Stores canonical gene information and metadata for all genes in the database.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for canonical gene metadata
- `HGNCID` (TEXT) - HUGO Gene Nomenclature Committee ID for the canonical symbol
- `EnsemblID` (TEXT) - Ensembl database identifier for gene annotations
- `EntrezID` (INTEGER) - Entrez database identifier for the gene
- `CanonicalSymbol` (TEXT, UNIQUE, NOT NULL) - Canonical gene symbol used in returned results
- `CanonicalDescription` (TEXT) - Standardized description of the gene for display in results
- `Chromosome` (TEXT) - Chromosome location of the gene, compatible with unusual chromosome designations
- `ChromosomeLocation` (TEXT) - Detailed chromosomal location (e.g., "q21.1")

**Row Count:** 33,761

#### GeneIdentifiers

Stores alternative symbols and aliases for genes to enable comprehensive search functionality.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for unique gene identifier alias
- `CanonicalID` (INTEGER, FK → [GeneMetadata](#genemetadata).ID) - Reference to GeneMetadata for linking to the canonical symbol and description
- `Symbol` (TEXT) - Alternative symbol or alias for gene (e.g., an older or variant symbol)
- `Description` (TEXT) - Description of the gene associated with this alias

**Row Count:** 225,778

#### SignatureMetadata

Stores metadata for each L1000 signature including experimental conditions and identifiers.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for signature metadata
- `iLINCSID` (TEXT, UNIQUE, NOT NULL) - Unique identifier for LINCS signatures
- `CellLine` (TEXT) - Cell line used in the LINCS experiment
- `TimePointInfoID` (INTEGER, FK → [TimePointInfoLookup](#timepointinfolookup).ID) - Foreign key linking to time point unit lookup
- `Exemplar` (BOOLEAN, DEFAULT FALSE) - Indicates if this signature is an exemplar signature
- `ConcentrationInfoID` (INTEGER, FK → [ConcentrationInfoLookup](#concentrationinfolookup).ID) - Foreign key linking to concentration unit lookup
- `EntityName` (TEXT) - Entity or compound tested in the experiment
- `EntityTypeID` (INTEGER, FK → [EntityTypeLookup](#entitytypelookup).ID) - Foreign key linking to entity type lookup table

**Row Count:** 189,940

#### SignatureData

Records differential gene expression changes for each gene in each signature.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for gene expression data related to LINCS signatures
- `SignatureID` (INTEGER, NOT NULL, FK → [SignatureMetadata](#signaturemetadata).ID) - Foreign key linking to signature metadata
- `CanonicalGeneID` (INTEGER, NOT NULL, FK → [GeneMetadata](#genemetadata).ID) - Foreign key linking to canonical gene metadata
- `ExpressionValue` (REAL) - Differential expression value (i.e. log fold-change)
- `ExpressionSignificance` (REAL) - Statistical significance of expression change (i.e. p-value)

**Row Count:** 185,761,320

### Lookup Tables

#### EntityTypeLookup

Defines the types of experimental perturbations used in LINCS experiments.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for entity type
- `Type` (TEXT, UNIQUE, NOT NULL) - Type of entity, i.e., "Chemical Perturbagen", "Knockdown", "Overexpression"
- `TypeCode` (TEXT, UNIQUE, NOT NULL) - Short code for the entity type i.e. "CP", "OE" or "KD"

**Row Count:** 3

**Common Entity Types:**

- Chemical Perturbagen (CP) - Small molecule treatments
- Knockdown (KD/SH) - Gene knockdown experiments
- Overexpression (OE) - Gene overexpression experiments

#### TimePointInfoLookup

Stores standardized time point values and units used in experiments.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for time point unit
- `TimePointValue` (INTEGER, NOT NULL) - Integer value for the time point
- `TimePointUnit` (TEXT, UNIQUE, NOT NULL) - Unit of time, e.g., "h" for hours, "m" for minutes

**Row Count:** 9

#### ConcentrationInfoLookup

Stores concentration values with both original and standardized units for experimental treatments.

**Columns:**

- `ID` (INTEGER, PK) - Primary key for concentration unit
- `ConcentrationValue` (REAL, NOT NULL) - Value of the concentration
- `ConcentrationUnit` (TEXT, NOT NULL) - Unit of concentration, e.g., "uM" for micromolar, "nM" for nanomolar
- `StandardConcentrationValue` (REAL, NOT NULL) - Standardized concentration value with up or downscaling
- `StandardConcentrationUnit` (TEXT, NOT NULL) - Standardized unit of concentration

**Row Count:** 51

## Relationships

The database uses foreign key relationships to maintain data integrity:

- `[GeneIdentifiers](#geneidentifiers).CanonicalID` → `[GeneMetadata](#genemetadata).ID`
- `[SignatureMetadata](#signaturemetadata).TimePointInfoID` → `[TimePointInfoLookup](#timepointinfolookup).ID`
- `[SignatureMetadata](#signaturemetadata).ConcentrationInfoID` → `[ConcentrationInfoLookup](#concentrationinfolookup).ID`
- `[SignatureMetadata](#signaturemetadata).EntityTypeID` → `[EntityTypeLookup](#entitytypelookup).ID`
- `[SignatureData](#signaturedata).SignatureID` → `[SignatureMetadata](#signaturemetadata).ID`
- `[SignatureData](#signaturedata).CanonicalGeneID` → `[GeneMetadata](#genemetadata).ID`

## Data Characteristics

- **Gene Coverage:** The database contains canonical symbols and metadata for genes measured in L1000 experiments
- **Signature Types:** Includes knockdown, overexpression, and chemical perturbation signatures
- **Expression Data:** Stores log2 fold-change values and statistical significance measures
- **Normalization:** Uses lookup tables to standardize time points, concentrations, and entity types
- **Searchability:** Gene identifiers table enables search by alternative symbols and aliases

## Usage

This database is accessed by the aLINCS REST API server to provide:

- Gene metadata and signature counts
- Signature details and experimental conditions
- Gene expression values within signatures
- Search functionality across genes and signatures
