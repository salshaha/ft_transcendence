const content = {
  privacy: {
    title: "Privacy Policy",
    intro: "This Privacy Policy explains how Team-Platform handles information when you use this educational collaboration application.",
    sections: [
      ["Information the platform uses", "Depending on the features you use, the platform may process account details such as your name, email address, student ID, role, and profile information. It may also process information you submit or create, including project submissions, tasks, comments, team messages, skills, grades, and activity or presence events."],
      ["How information is used", "Information is used to authenticate users, operate student and instructor workspaces, organize teams and projects, support collaboration, display grades and feedback, maintain security, and troubleshoot the service."],
      ["Collaboration and visibility", "Some information is shared with other users as part of the platform's normal functions. For example, team members may see team tasks, comments, messages, and shared submissions; instructors and authorized administrators may access information needed to manage courses and evaluate work. Do not post information in a shared area unless you are comfortable with its intended audience seeing it."],
      ["Security", "The application uses access controls, authenticated sessions, request protections, and server-side authorization checks. No internet-connected service can guarantee absolute security. Keep your password private and notify the platform administrator if you suspect unauthorized access."],
      ["Retention and deletion", "Information is retained as needed to operate the platform and support its educational records and administrative functions. Retention periods and deletion requests are handled by the organization operating this deployment. Contact your platform administrator for details or to request access, correction, or deletion where applicable."],
      ["Third-party services", "A deployment may enable integrations such as Microsoft sign-in. When enabled, those services process information under their own privacy terms. The platform's operator should disclose any additional integrations used by a particular deployment."],
      ["Changes and contact", "This policy may be updated as the application or its deployment changes. The current version will be published on this page. For privacy questions, contact the administrator or organization that provided access to your Team-Platform instance."]
    ]
  },
  terms: {
    title: "Terms of Service",
    intro: "These Terms govern access to and use of Team-Platform, an educational project and team-collaboration application.",
    sections: [
      ["Using your account", "Provide accurate account information, keep your sign-in credentials confidential, and use only accounts assigned or registered to you. You are responsible for activity performed through your account. Notify the platform administrator if you believe your account has been compromised."],
      ["Acceptable use", "Use the platform for its intended educational and collaboration purposes. Do not attempt to access another user's account or data without permission, interfere with the service, bypass security controls, upload malicious content, or use the platform in violation of applicable law or your institution's policies."],
      ["Projects and submitted content", "You remain responsible for content you submit, including project files, comments, messages, and profile information. Submit only material you have the right to use and share. You grant the platform operator permission to store, process, and display that content as needed to provide the platform's features to their intended audiences."],
      ["Academic records and collaboration", "Grades, feedback, tasks, and team information are provided to support educational workflows. Follow your institution's rules on academic integrity, collaboration, attribution, and acceptable use. The platform does not replace official institutional policies or procedures."],
      ["Availability and changes", "Features may be changed, suspended, or unavailable during maintenance or because of technical issues. The platform is provided as an educational service and, to the extent permitted by applicable law, without a guarantee that it will always be uninterrupted or error-free."],
      ["Suspension and termination", "The organization operating the deployment may restrict or suspend access when reasonably necessary to protect users, enforce these Terms, comply with institutional rules, or maintain the service."],
      ["Updates and contact", "These Terms may be updated when the application or its deployment changes. Continued use after an updated version is published means you acknowledge the revised Terms. For questions, contact the administrator or organization that provided access to your Team-Platform instance."]
    ]
  }
};

export default function LegalPage({ type, onBack }) {
  const page = content[type] || content.privacy;
  return (
    <main className="min-h-screen bg-[#f5faf9] px-5 py-12 pb-24 text-[#254348] sm:px-8">
      <article className="mx-auto max-w-3xl rounded-2xl border border-[#dce9e7] bg-white p-7 shadow-sm sm:p-10">
        <button type="button" onClick={onBack} className="mb-8 text-sm font-semibold text-[#397d78] hover:underline">
          ← Back to Team-Platform
        </button>
        <p className="mb-2 text-xs font-bold uppercase tracking-[0.18em] text-[#6d898b]">Team-Platform</p>
        <h1 className="mb-3 text-3xl font-semibold">{page.title}</h1>
        <p className="mb-8 leading-7 text-[#60797b]">{page.intro}</p>
        <p className="mb-6 text-xs text-[#789092]">Last updated: December 12, 2026</p>
        <div className="space-y-7">
          {page.sections.map(([heading, body]) => (
            <section key={heading}>
              <h2 className="mb-2 text-lg font-semibold">{heading}</h2>
              <p className="leading-7 text-[#526c6e]">{body}</p>
            </section>
          ))}
        </div>
        <div className="mt-10 border-t border-[#e5eeee] pt-6 text-sm text-[#6d898b]">
          <a className="font-semibold text-[#397d78] hover:underline" href="?view=privacy-policy">Privacy Policy</a>
          <span className="px-2">·</span>
          <a className="font-semibold text-[#397d78] hover:underline" href="?view=terms-of-service">Terms of Service</a>
        </div>
      </article>
    </main>
  );
}
