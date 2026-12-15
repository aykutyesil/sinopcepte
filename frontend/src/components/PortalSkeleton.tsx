/** Oturum kontrolü sürerken boş beyaz ekran yerine sayfanın iskeleti. */
export function PortalSkeleton() {
  const block = "rounded-xl bg-[#E3ECF0] animate-pulse";
  return (
    <div
      className="max-w-[1920px] mx-auto flex min-h-screen w-full lg:px-[5%] bg-[#F4F8FA]"
      aria-busy="true"
      aria-label="Sayfa yükleniyor"
      role="status"
    >
      <div className="hidden sm:flex w-20 md:w-56 shrink-0 flex-col gap-2 border-r border-[#D6E4EA] p-3 md:p-4">
        <div className={`${block} mb-4 h-10`} />
        {[0, 1, 2, 3].map((i) => (
          <div key={i} className={`${block} h-10`} />
        ))}
      </div>
      <div className="flex-1 min-w-0 p-2.5 xs:p-3 sm:p-6 space-y-4">
        <div className={`${block} h-7 w-32`} />
        <div className={`${block} h-11`} />
        <div className="flex gap-2">
          {[0, 1, 2, 3].map((i) => (
            <div key={i} className={`${block} h-9 w-20 rounded-full`} />
          ))}
        </div>
        <div className={`${block} h-[240px] sm:h-[300px] rounded-2xl`} />
        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-3">
          {[0, 1, 2, 3, 4, 5].map((i) => (
            <div key={i} className={`${block} h-24 rounded-2xl`} />
          ))}
        </div>
      </div>
      <div className="hidden lg:block w-72 xl:w-80 shrink-0 p-5">
        <div className={`${block} h-72 rounded-2xl`} />
      </div>
      <span className="sr-only">Yükleniyor</span>
    </div>
  );
}
