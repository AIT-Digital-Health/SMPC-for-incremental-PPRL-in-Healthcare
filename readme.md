</> Markdown
# SMPC-for-incremental-PPRL-in-Healthcare

Secure Multiparty Computation for Incremental Privacy Preserving Record Linkage in Healthcare Applications

Demonstration code to proof feasibility and estimate runtime and meomory requirements. 
Not intended for use in rearl-world-applications. 

## 📖 Table of Contents
- [About](#about)
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Authors](#authors)

---

# 📌 About

Privacy-Preserving Record Linkage (PPRL) in healthcare concerns the linking of distributed datasets, ensuring that overlapping patients are linked, without disclosing the patients’ identities. There are several PPRL solutions available. Some of those support incremental linkage, i.e. adding new datasets without the need to contact each data source whenever new data arriveis available. Other solutions are based on Secure Multi-Party Computation (SMPC), avoiding that any party ever needs to disclose their identifiable data to any other party. However, up to now, no incremental PPRL solution based on SMPC is available, combining the advantages of both approaches. 

We propose an incremental PPRL approach based on SMPC via garbled circuits and the Yao protocol. Identity data are masked with a random string at the local sources by a bit-wise XOR operation. The masked string is sent to one, the mask to the other PPRL server. The two servers then compare the new data with all previously sent data by testing equality of the data via the Yao protocol.  

Details will be published in a scientific journal - the link will be provided here after publication.

---

# ✨ Features

- Performs PPRL based on SMPC as described above
- Runs a performance test measuring memory needs and runtime as well as errors with different numbers of pre-existing patients and different hash lengths

---

# ⚙️ Installation

## Prerequisites
- Matlab

## Steps
- Add source file directory to Matlab path

---
# Usage
- Run function runPerformanceEvaluations 

---
# 👨‍💻 Authors
Dieter Hayn, Philipp Rotman, Stephan Krenn, Emanuel Sandner, Karl Kreiner, Günter Schreier