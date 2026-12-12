export default function LegalFooter() {
  return (
    <footer className="fixed bottom-0 left-0 right-0 z-40 flex justify-center gap-5 border-t border-[#dce9e7] bg-white/95 px-4 py-2 text-xs text-[#668184] backdrop-blur">
      <a className="hover:text-[#397d78] hover:underline" href="?view=privacy-policy">Privacy Policy</a>
      <a className="hover:text-[#397d78] hover:underline" href="?view=terms-of-service">Terms of Service</a>
    </footer>
  );
}
