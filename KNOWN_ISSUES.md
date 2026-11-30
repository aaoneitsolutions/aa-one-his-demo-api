# Known Issues

- Login, patient intake and SOA are connected; downstream clinical and operational module cards still show synthetic prototype content rather than live API data.
- Two HTTP-process tests are skipped unless a separately started application server is provided.
- SOA is integrated and printable; browser print output still depends on the workstation's approved printer and page settings.
- SOA allocation input is user-supplied and requires billing-user review; no live PhilHealth adjudication exists.
- Candidate YAKAP, FHSIS, Telemedicine and Interoperability schemas are not government- or provider-validated and cannot transmit externally.
- Development login/header context must remain disabled in any production configuration.
- Release package is an engineering candidate and is not digitally signed for production distribution.
- The integrated interface must be opened through the running LAN application address (`http://127.0.0.1:3000/` for this workstation). Opening `prototype/index.html` with a `file:///` address cannot reach the same-origin API and is unsupported.
- Digital form wording is synthetic placeholder content and requires hospital legal, clinical, privacy and records approval. Canvas signatures are a candidate capture method, not a legal-validity or production-security certification.
- Clinician-authenticated notes are immutable after signing, but a connected addendum/correction screen and independent professional-credential verification remain future work.
- Connected workflow records persist in PostgreSQL, but the on-screen step completion indicators reset when the page reloads; encounter-history reconstruction is pending.
- The connected workflow uses demonstration prices and does not perform live payer adjudication, inventory consumption or accounting integration.
## v4.6 boundaries

- Remote internet access is intentionally not enabled; the demo requires the workstation to be running.
- Queue progress reconstruction uses the current encounter progress read model; older queue records created before encounter linkage may not display as encounter-specific.
- Backup/restore evidence is a local rehearsal, not an independent disaster-recovery certification.
