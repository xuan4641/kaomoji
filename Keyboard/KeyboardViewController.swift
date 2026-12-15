import UIKit
struct Group: Decodable { let category: String; let keywords: [String]; let items: [String] }
final class KeyboardViewController: UIInputViewController {
 private var groups: [Group] = []
 private let stack = UIStackView(), suggestions = UIStackView()
 private var lastSpace = Date.distantPast
 private var cursorX: CGFloat = 0
 private var cursorActive = false
 private var mode = "推薦"
 private let prefs = UserDefaults.standard
 override func viewDidLoad() { super.viewDidLoad()
  if let url = Bundle.main.url(forResource: "kaomoji", withExtension: "json"), let data = try? Data(contentsOf: url) { groups = (try? JSONDecoder().decode([Group].self, from: data)) ?? [] }
  view.backgroundColor = UIColor(red:230/255.0,green:242/255.0,blue:1,alpha:1)
  stack.axis = .vertical; stack.spacing = 4; stack.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(stack)
  NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:4),stack.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-4),stack.topAnchor.constraint(equalTo:view.topAnchor,constant:4),stack.bottomAnchor.constraint(equalTo:view.bottomAnchor,constant:-4)])
  let tabs = row(); for t in ["推薦","全部","收藏","最近"] { tabs.addArrangedSubview(button(t){ [weak self] in self?.mode=t; self?.refresh() }) }; stack.addArrangedSubview(tabs)
  let scroll=UIScrollView(); suggestions.spacing=8; suggestions.translatesAutoresizingMaskIntoConstraints=false; scroll.addSubview(suggestions); NSLayoutConstraint.activate([suggestions.leadingAnchor.constraint(equalTo:scroll.contentLayoutGuide.leadingAnchor),suggestions.trailingAnchor.constraint(equalTo:scroll.contentLayoutGuide.trailingAnchor),suggestions.topAnchor.constraint(equalTo:scroll.contentLayoutGuide.topAnchor),suggestions.bottomAnchor.constraint(equalTo:scroll.contentLayoutGuide.bottomAnchor),suggestions.heightAnchor.constraint(equalTo:scroll.frameLayoutGuide.heightAnchor),scroll.heightAnchor.constraint(equalToConstant:44)]); stack.addArrangedSubview(scroll)
  for line in ["qwertyuiop","asdfghjkl","zxcvbnm"] { let r=row(); for c in line { r.addArrangedSubview(button(String(c)){[weak self] in self?.textDocumentProxy.insertText(String(c));self?.refresh()}) }; stack.addArrangedSubview(r) }
  let r=row(); let globe=UIButton(type:.system); globe.setTitle("🌐",for:.normal); globe.backgroundColor=UIColor(red:185/255.0,green:218/255.0,blue:245/255.0,alpha:1); globe.layer.cornerRadius=7; globe.addTarget(self,action:#selector(handleInputModeList(from:with:)),for:.allTouchEvents); r.addArrangedSubview(globe)
  let space = button("空白"){[weak self] in self?.spaceTap()}; let hold = UILongPressGestureRecognizer(target:self, action:#selector(spaceHold(_:))); hold.minimumPressDuration = 0.35; hold.cancelsTouchesInView = true; space.addGestureRecognizer(hold); r.addArrangedSubview(space);r.addArrangedSubview(button("⌫"){[weak self] in self?.textDocumentProxy.deleteBackward();self?.refresh()});r.addArrangedSubview(button("↵"){[weak self] in self?.textDocumentProxy.insertText("\n");self?.refresh()});stack.addArrangedSubview(r);refresh()
 }
 private func spaceTap() {
  guard !cursorActive else { return }
  let now = Date()
  if now.timeIntervalSince(lastSpace) < 0.45, let context = textDocumentProxy.documentContextBeforeInput, context.hasSuffix(" "), context.dropLast().last?.isLetter == true {
   textDocumentProxy.deleteBackward(); textDocumentProxy.insertText(". "); lastSpace = .distantPast
  } else { textDocumentProxy.insertText(" "); lastSpace = now }
  refresh()
 }
 @objc private func spaceHold(_ gesture: UILongPressGestureRecognizer) {
  let x = gesture.location(in:view).x
  switch gesture.state {
  case .began: cursorActive = true; cursorX = x; lastSpace = .distantPast; (gesture.view as? UIButton)?.setTitle("移動游標",for:.normal)
  case .changed:
   let steps = Int((x-cursorX)/12)
   if steps != 0 { textDocumentProxy.adjustTextPosition(byCharacterOffset:steps); cursorX += CGFloat(steps)*12 }
  case .ended,.cancelled,.failed: cursorActive = false; (gesture.view as? UIButton)?.setTitle("空白",for:.normal); refresh()
  default: break
  }
 }
 private func row()->UIStackView { let r=UIStackView();r.distribution = .fillEqually;r.spacing=3;return r }
 private func button(_ title:String,_ action:@escaping ()->Void)->UIButton { let b=UIButton(type:.system);b.setTitle(title,for:.normal);b.backgroundColor = ["推薦","全部","收藏","最近","⌫","↵"].contains(title) ? UIColor(red:185/255.0,green:218/255.0,blue:245/255.0,alpha:1) : .white;b.setTitleColor(UIColor(red:49/255.0,green:85/255.0,blue:117/255.0,alpha:1),for:.normal);b.layer.cornerRadius=7;b.heightAnchor.constraint(greaterThanOrEqualToConstant:38).isActive=true;b.addAction(UIAction{_ in action()},for:.touchUpInside);return b }
 private func save(_ key:String,_ s:String){ let old=prefs.stringArray(forKey:key) ?? [];prefs.set(Array(([s]+old.filter{$0 != s}).prefix(40)),forKey:key) }
 private func refresh(){ for v in suggestions.arrangedSubviews { suggestions.removeArrangedSubview(v);v.removeFromSuperview() };let context=String((textDocumentProxy.documentContextBeforeInput ?? "").suffix(80)).lowercased();let all=groups.flatMap{$0.items};let hits=groups.filter{g in g.keywords.contains{context.contains($0)}}.flatMap{$0.items};let items:[String];switch mode{case "全部":items=all;case "收藏":items=prefs.stringArray(forKey:"favorites") ?? [];case "最近":items=prefs.stringArray(forKey:"recent") ?? [];default:items=hits.isEmpty ? Array(all.prefix(6)):hits};for s in items{let b=button(s){[weak self] in self?.textDocumentProxy.insertText(s);self?.save("recent",s);self?.refresh()};suggestions.addArrangedSubview(b);suggestions.addArrangedSubview(button("☆"){[weak self] in self?.save("favorites",s)})} }
 override func textDidChange(_ textInput: UITextInput?) { super.textDidChange(textInput);refresh() }
}
