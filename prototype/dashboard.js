const token=sessionStorage.getItem('aaone.accessToken'),api=window.AAONE_CONFIG.apiBase;if(!token)location.replace('index.html');
const authHeaders=()=>({'authorization':`Bearer ${token}`});
async function loadSession(){try{const [session,ready]=await Promise.all([fetch(`${api}/auth/session`,{headers:authHeaders(),cache:'no-store'}),fetch(`${api}/health/ready`,{cache:'no-store'})]);if(session.status===401){sessionStorage.clear();location.replace('index.html');return}if(!session.ok)throw new Error();const value=await session.json();document.querySelector('#facility-name').textContent=value.facility.legalName;document.querySelector('#user-name').textContent=value.user.displayName;document.querySelector('#username').textContent=value.user.username;document.querySelector('#service-state').textContent=ready.ok?'LAN service ready':'Service degraded';}catch{document.querySelector('#service-state').textContent='Service unavailable';}}

const modules = {
  Dashboard: ['Queue monitoring', 'Synthetic encounter activity', 'Bed and result status', 'Operational safety notices'],
  QMS: ['Issue pre-registration ticket', 'Call or hold queue token', 'Priority queue review', 'Synthetic service counters'],
  Patients: ['Search synthetic patients', 'Register synthetic identity', 'Review duplicate candidates', 'Patient-context safety banner'],
  Outpatient: ['Clinic appointments and walk-ins', 'Laboratory or imaging-only visits', 'Therapy and minor procedures', 'Day surgery without overnight admission'],
  'YAKAP Readiness': ['Open synthetic primary-care workspace', 'Member empanelment readiness', 'Health profile and preventive-care plan', 'Certification and submission remain disabled'],
  'FHSIS Readiness': ['Open synthetic reporting workspace', 'Versioned indicator definitions', 'Monthly, quarterly and annual aggregation', 'DOH submission remains disabled'],
  Telemedicine: ['Open synthetic teleconsultation workspace', 'Identity, consent and location checks', 'Clinical documentation and follow-up', 'Video provider and production access disabled'],
  Interoperability: ['Open synthetic qualification workspace', 'Versioned PH Core/FHIR candidate profiles', 'Consent, validation and reconciliation evidence', 'Government endpoints remain disabled'],
  'Readiness Matrix': ['Open consolidated executive readiness view', 'Compare foundations, prototypes and validation gaps', 'Review production gates and evidence owners', 'No compliance claim until every mandatory gate passes'],
  Emergency: ['Rapid or unidentified-patient registration', 'Triage, acuity and immediate treatment', 'Emergency diagnostics and observation', 'Disposition: discharge, admit, transfer or other outcome'],
  Observation: ['ER or short-stay monitoring', 'Admission decision pending', 'Post-procedure monitoring', 'Discharge or convert to linked inpatient encounter'],
  Clinical: ['Open synthetic encounter', 'Draft clinical note', 'Sign and amend workflow', 'Allergy and safety context'],
  'Clinical Coding': ['Search versioned ICD-10 diagnosis codes', 'Search versioned RVS procedure codes', 'Apply codes to an encounter', 'Audit coding changes'],
  Laboratory: ['Laboratory orders and specimen collection', 'Manual result entry and verification', 'Reference ranges and critical results', 'Laboratory quality and attachment tracking'],
  Radiology: ['X-ray, CT, MRI and ultrasound orders', 'Scheduling and modality worklists', 'Manual report entry and verification', 'Radiology attachments and final reports'],
  'Physical Therapy': ['Therapy referral and evaluation', 'Treatment plan and session notes', 'Attendance and progress tracking', 'Charge capture and discharge goals'],
  Dialysis: ['Dialysis referral and scheduling', 'Pre-, intra- and post-treatment observations', 'Access and treatment record', 'Charge capture and safety review'],
  Inpatient: ['Formal admission and attending service', 'Bed assignment and transfer', 'Emergency-to-inpatient linked conversion', 'Discharge safety gates'],
  Pharmacy: ['Medication orders', 'Allergy checks', 'Dispensing queue', 'Administration matching'],
  Inventory: ['Stock on hand', 'Lot and expiry review', 'Controlled deductions', 'Reorder alerts'],
  Billing: ['Open synthetic hospital SOA', 'Cashier receipts and payment history', 'Discount and assistance allocation', 'PhilHealth benefit allocation'],
  Reports: ['Patient-wise and visit-wise census', 'Laboratory and radiology activity', 'Inpatient, surgery and services utilization', 'Revenue and doctor-wise revenue'],
  Claims: ['Validate claim package', 'Versioned export', 'Not-submitted boundary', 'Synthetic issue queue'],
  Sharing: ['Consent registry', 'Authorized scope', 'Access evidence', 'Finance excluded'],
  Administration: ['Hospital employee user accounts', 'Role assignment and permissions', 'MFA and sessions', 'Audit export', 'Licensing and support'],
  'Master Data': ['ICD-10 and RVS catalogues', 'Services and charge master', 'Laboratory and radiology services', 'Room and accommodation rates', 'PhilHealth and HMO mappings']
};
const nav = document.querySelector('#nav'), content = document.querySelector('#module-content'), title = document.querySelector('#module-title'), crumb = document.querySelector('#current-module');
function show(name) {
  title.textContent = name; crumb.textContent = name;
  content.innerHTML = modules[name].map((item, index) => `<div class="card"><b>${item}</b><span>${index === 0 ? 'Primary synthetic workflow' : 'Demonstration navigation only'}</span></div>`).join('');
  if (name === 'Billing') {
    const openBills = document.createElement('button');
    openBills.textContent = 'Open patient bill register';
    openBills.addEventListener('click', () => location.href = 'bills.html');
    content.prepend(openBills);
    const openSoa = document.createElement('button');
    openSoa.textContent = 'View printable synthetic SOA';
    openSoa.addEventListener('click', () => location.href = 'soa.html');
    content.prepend(openSoa);
    const openFees = document.createElement('button');
    openFees.textContent = 'Open professional fees & doctor settlements';
    openFees.addEventListener('click', () => location.href = 'provider-settlements.html');
    content.prepend(openFees);
    const openDemoBills = document.createElement('button');
    openDemoBills.textContent = 'View synthetic sample bills';
    openDemoBills.addEventListener('click', () => location.href = 'demo-bills.html');
    content.prepend(openDemoBills);
  }
  if (name === 'Reports') {
    const openReports = document.createElement('button');
    openReports.textContent = 'Open management reports workspace';
    openReports.addEventListener('click', () => location.href = 'reports.html');
    content.prepend(openReports);
  }
  if (name === 'Administration') { const b=document.createElement('button'); b.textContent='Open user and role administration'; b.addEventListener('click',()=>location.href='administration.html'); content.prepend(b); }
  if (name === 'Master Data') { const b=document.createElement('button'); b.textContent='Open master data management'; b.addEventListener('click',()=>location.href='master-data.html'); content.prepend(b); }
  if (name === 'Clinical') {
    const note = document.createElement('p');
    note.textContent = 'Create an encounter through Patient Registration & Intake, then continue to Digital Forms & Clinical Records.';
    content.prepend(note);
  }
  if (name === 'Clinical Coding') {
    const openCoding = document.createElement('button');
    openCoding.textContent = 'Open ICD-10 / RVS coding catalog';
    openCoding.addEventListener('click', () => location.href = 'coding.html');
    content.prepend(openCoding);
  }
  if (name === 'Patients' || name === 'Outpatient' || name === 'Emergency' || name === 'Inpatient' || name === 'Laboratory' || name === 'Radiology' || name === 'Physical Therapy' || name === 'Dialysis') {
    const openVisits = document.createElement('button');
    openVisits.textContent = 'Open visit-wise patient register';
    openVisits.addEventListener('click', () => location.href = name === 'Inpatient' ? 'visits.html?view=ipd' : name === 'Outpatient' ? 'visits.html?view=outpatient' : 'visits.html');
    content.prepend(openVisits);
    const openIntake = document.createElement('button');
    openIntake.textContent = 'Open patient registration & intake';
    openIntake.addEventListener('click', () => location.href = 'intake.html');
    content.prepend(openIntake);
    const openChart = document.createElement('button');
    openChart.textContent = 'View synthetic patient chart examples';
    openChart.addEventListener('click', () => location.href = 'demo-chart.html');
    content.prepend(openChart);
  }
  if (name === 'YAKAP Readiness') {
    const openYakap = document.createElement('button');
    openYakap.textContent = 'Open synthetic YAKAP readiness workspace';
    openYakap.addEventListener('click', () => location.href = 'yakap.html');
    content.prepend(openYakap);
  }
  if (name === 'FHSIS Readiness') {
    const openFhsis = document.createElement('button');
    openFhsis.textContent = 'Open synthetic FHSIS readiness workspace';
    openFhsis.addEventListener('click', () => location.href = 'fhsis.html');
    content.prepend(openFhsis);
  }
  if (name === 'Telemedicine') {
    const openTelemedicine = document.createElement('button');
    openTelemedicine.textContent = 'Open synthetic telemedicine workspace';
    openTelemedicine.addEventListener('click', () => location.href = 'telemedicine.html');
    content.prepend(openTelemedicine);
  }
  if (name === 'Interoperability') {
    const openInterop = document.createElement('button');
    openInterop.textContent = 'Open synthetic interoperability workspace';
    openInterop.addEventListener('click', () => location.href = 'interoperability.html');
    content.prepend(openInterop);
  }
  if (name === 'Readiness Matrix') {
    const openReadiness = document.createElement('button');
    openReadiness.textContent = 'Open consolidated readiness matrix';
    openReadiness.addEventListener('click', () => location.href = 'readiness.html');
    content.prepend(openReadiness);
  }
  [...nav.children].forEach((button) => button.classList.toggle('active', button.textContent === name));
}
Object.keys(modules).forEach((name) => { const button = document.createElement('button'); button.textContent = name; button.addEventListener('click', () => show(name)); nav.append(button); });
document.querySelector('#logout').addEventListener('click',async()=>{try{await fetch(`${api}/auth/logout`,{method:'POST',headers:authHeaders()});}finally{sessionStorage.clear();location.replace('index.html');}});
loadSession();
show('Dashboard');
