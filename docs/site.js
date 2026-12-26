const de = document.documentElement.lang === 'de'
const decisions = de
  ? ['Erlaubt', 'Gesperrt', 'Nachweis fehlt']
  : ['Allowed', 'Restricted', 'Needs signal']

function updateExample() {
  const lower = Number(document.querySelector('input[name=age]:checked').value)
  for (const result of document.querySelectorAll('output[data-minimum]')) {
    const allowed = lower >= Number(result.dataset.minimum)
    result.classList.toggle('pass', allowed)
    result.classList.toggle('unknown', lower < 0)
    result.value = decisions[lower < 0 ? 2 : allowed ? 0 : 1]
  }
}

document.querySelector('.ranges').addEventListener('change', updateExample)
window.addEventListener('pageshow', updateExample)

for (const button of document.querySelectorAll('[data-copy]')) {
  const target = document.getElementById(button.dataset.copy)
  const label = button.querySelector('span')
  const original = label.textContent
  let timer
  label.setAttribute('aria-live', 'polite')
  button.addEventListener('click', async () => {
    clearTimeout(timer)
    try {
      await navigator.clipboard.writeText(target.textContent)
      label.textContent = de ? 'Kopiert ✓' : 'Copied ✓'
    } catch {
      const selection = getSelection()
      const range = document.createRange()
      range.selectNodeContents(target)
      selection.removeAllRanges()
      selection.addRange(range)
      label.textContent = de ? 'Markiert · ⌘C' : 'Selected · ⌘C'
    }
    timer = setTimeout(() => { label.textContent = original }, 2400)
  })
}
