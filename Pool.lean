import Mathlib.Data.Real.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Algebra.BigOperators.Ring.Finset
namespace Pool
abbrev I := Fin 4
abbrev X := I → ℝ
def R (u : ℝ) := max u 0
inductive Gate where
| pos (i : I)
| neg (i : I)
| diff (i j : I)
deriving DecidableEq
open Gate
def run : Gate → X → ℝ
| pos i, x => R (x i)
| neg i, x => R (-x i)
| diff i j, x => R (x i-x j)
def slot : Gate → ℕ
| pos i | diff i _ => i.val
| neg _ => 4

inductive Lin (S : Finset Gate) : (X → ℝ) → Prop where
| bias (b : ℝ) : Lin S (fun _ => b)
| term {f} (g : Gate) (h : g ∈ S) (w : ℝ) (l : Lin S f) :
    Lin S (fun x => w * run g x + f x)
inductive Net (S : Finset Gate) : (X → ℝ) → Prop where
| bias (b : ℝ) : Net S (fun _ => b)
| unit {f g} (w : ℝ) (l : Lin S f) (n : Net S g) :
    Net S (fun x => w * R (f x) + g x)

def Exact (f : X → ℝ) := ∀ x i, (∀ j, x j ≤ x i) → f x = x i
variable {S : Finset Gate} {f : X → ℝ}
theorem same (n : Net S f) {x y : X} (h : ∀ g ∈ S, run g x = run g y) :
    f x = f y := by
  have affine {a} (l : Lin S a) : a x = a y := by
    induction l with
    | bias => rfl
    | term g hg w l ih => simp only [h g hg,ih]
  induction n with
  | bias => rfl
  | unit w l _ ih => simp only [affine l,ih]

theorem separate (n : Net S f) (e : Exact f) (x y : X) (i : I)
    (hx : ∀ j, x j ≤ x i) (hy : ∀ j, y j ≤ y i) (ne : x i ≠ y i) :
    ∃ g ∈ S, run g x ≠ run g y := by
  by_contra! h
  exact ne ((e x i hx).symm.trans ((same n h).trans (e y i hy)))

theorem forced (n : Net S f) (e : Exact f) (small : S.card ≤ 5) :
    ∃ d : I, neg d ∈ S ∧ pos d ∈ S ∧
      (∀ k, neg k ∈ S → k = d) ∧
      (∀ i, i ≠ d → (pos i ∈ S ∨ diff i d ∈ S) ∧ ¬ (pos i ∈ S ∧ diff i d ∈ S)) ∧
      (∀ i j, diff i j ∈ S → j = d) := by
  obtain ⟨u,hu,du⟩ := separate n e (fun _ => -2) (fun _ => -1) 0
    (fun _ => le_rfl) (fun _ => le_rfl) (by norm_num)
  obtain ⟨d,hd⟩ : ∃ d, neg d ∈ S := by
    cases u with
    | neg d => exact ⟨d,hu⟩
    | _ => simp [run,R,max_def] at du
  have src (i : I) : i.val ∈ S.image slot := by
    obtain ⟨g,hg,dg⟩ := separate n e (fun j => if j = i then 1 else 0)
      (fun j => if j = i then 2 else 0) i
      (by intro j; simp only [if_true]; split_ifs <;> norm_num) (by intro j; simp only [if_true]; split_ifs <;> norm_num) (by norm_num)
    refine Finset.mem_image.mpr ⟨g,hg,?_⟩
    cases g with
    | pos j => by_cases a : j=i <;> simp [run,slot,a] at dg ⊢
    | neg j => by_cases a : j=i <;> simp [run,R,a,max_def] at dg
    | diff j k =>
      by_cases a : j=i
      · simp [slot,a]
      by_cases b : k=i <;> simp [run,R,a,b,max_def] at dg
  have inc : Finset.range 5 ⊆ S.image slot := by
    intro a ha
    have := Finset.mem_range.mp ha
    by_cases b : a < 4
    · exact src ⟨a,b⟩
    exact Finset.mem_image.mpr ⟨neg d,hd,by simp [slot]; omega⟩
  have le := Finset.card_le_card inc
  rw [Finset.card_range] at le
  have inj := Finset.injOn_of_card_image_eq (le_antisymm Finset.card_image_le (small.trans le))
  have pd : pos d ∈ S := by
    obtain ⟨g,hg,dg⟩ := separate n e (fun j => if j = d then 1 else -2)
      (fun j => if j = d then 2 else -1) d
      (by intro j; simp only [if_true]; split_ifs <;> norm_num) (by intro j; simp only [if_true]; split_ifs <;> norm_num) (by norm_num)
    cases g with
    | neg j =>
      have hj : neg j = neg d := inj hg hd rfl
      cases hj
      norm_num [run,R,max_def] at dg
    | pos j =>
      by_cases a : j=d
      · exact a ▸ hg
      norm_num [run,R,a,max_def] at dg
    | diff j k =>
      simp only [run] at dg
      split_ifs at dg <;> norm_num at dg
  have star : ∀ i j, diff i j ∈ S → j = d := by
    intro i j h
    by_contra jd
    have id : i ≠ d := by
      intro he
      subst i
      cases (show diff d j = pos d from inj h pd rfl)
    obtain ⟨g,hg,dg⟩ := separate n e
      (fun a => if a=d then 0 else if a=i then 1 else -2)
      (fun a => if a=d then 0 else if a=i then 2 else -1) i
      (by intro a; simp only [if_neg id,if_true]; split_ifs <;> norm_num)
      (by intro a; simp only [if_neg id,if_true]; split_ifs <;> norm_num)
      (by norm_num [id])
    cases g with
    | neg a =>
      cases (show neg a = neg d from inj hg hd rfl)
      simp [run] at dg
    | pos a =>
      have ai : a ≠ i := by rintro rfl; cases (show pos a = diff a j from inj hg h rfl)
      by_cases ad : a=d <;> norm_num [run,R,ai,ad,max_def] at dg
    | diff a b =>
      have ad : a ≠ d := by rintro rfl; cases (show diff a b = pos a from inj hg pd rfl)
      by_cases bd : b=d
      · have ai : a ≠ i := by
          intro eq
          subst a
          have := (show diff i b = diff i j from inj hg h rfl)
          cases this
          contradiction
        norm_num [run,R,ad,ai,bd,max_def] at dg
      simp only [run,if_neg ad,if_neg bd] at dg
      split_ifs at dg <;> norm_num at dg
  refine ⟨d,hd,pd,?_,?_,star⟩
  · intro k hk
    cases (show neg k = neg d from inj hk hd rfl)
    rfl
  intro i _
  constructor
  · obtain ⟨g,hg,hs⟩ := Finset.mem_image.mp (src i)
    cases g with
    | neg k => simp [slot] at hs; omega
    | pos k =>
      have h : k = i := Fin.ext hs
      subst k
      exact Or.inl hg
    | diff k j =>
      have h : k = i := Fin.ext hs
      subst k
      have hj := star i j hg
      subst j
      exact Or.inr hg
  · rintro ⟨hp,hg⟩
    cases (show pos i = diff i d from inj hp hg rfl)
#print axioms forced

noncomputable def slope (b : ℝ) := if b = 0 then (1:ℝ) else if b > 0 then 2 else 0
theorem localOdd (b m : ℝ) :
    ∃ r : ℝ, 0 < r ∧ ∀ t : ℝ, 0 < t → t < r →
      R (b+t*m) - R (b+(-t)*m) = t*m*slope b := by
  by_cases h : b=0
  · refine ⟨1,by norm_num,?_⟩
    intro t _ _
    simp [R,slope,h,max_def]
    split_ifs <;> linarith
  refine ⟨|b|/(|m|+1),div_pos (abs_pos.mpr h) (by linarith [abs_nonneg m]),?_⟩
  intro t ht tr
  have l := (lt_div_iff₀ (by linarith [abs_nonneg m] : 0 < |m|+1)).mp tr
  have a := mul_le_mul_of_nonneg_left (le_abs_self m) ht.le
  have c := mul_le_mul_of_nonneg_left (neg_le_abs m) ht.le
  rcases lt_or_gt_of_ne h with neg|pos
  · rw [abs_of_neg neg] at l
    simp [R,slope,h,not_lt.mpr neg.le,max_def]
    split_ifs <;> linarith
  · rw [abs_of_pos pos] at l
    simp [R,slope,h,pos,max_def]
    split_ifs <;> linarith

def path (d j : I) (t : ℝ) : X :=
  fun i => if i=d then 0 else 1+t*(if i=j then 2 else -1)
def Jet (A B C : ℝ → X) (g : X → ℝ) :=
  ∃ b u v w : ℝ, u+v+w = 0 ∧ ∀ t : ℝ, |t| < 1/2 →
    g (A t) = b+t*u ∧ g (B t) = b+t*v ∧ g (C t) = b+t*w

theorem gateJet {a b c d : I}
    (part : ∀ i : I, i ≠ d →
      (if i=a then (2:ℤ) else -1)+(if i=b then (2:ℤ) else -1)+(if i=c then (2:ℤ) else -1) = 0)
    (star : ∀ i j, diff i j ∈ S → j = d) (g) (h : g ∈ S) :
    Jet (path d a) (path d b) (path d c) (run g) := by
  have good (i j : I) (t : ℝ) (ht : |t| < 1/2) : 0 ≤ path d j t i := by
    rw [abs_lt] at ht
    unfold path
    split_ifs <;> linarith
  have base (i : I) : Jet (path d a) (path d b) (path d c) (run (pos i)) := by
    by_cases e : i=d
    · exact ⟨0,0,0,0,by norm_num,by simp [run,path,e,R]⟩
    refine ⟨1,if i=a then 2 else -1,if i=b then 2 else -1,if i=c then 2 else -1,?_,?_⟩
    · have r := part i e
      split_ifs at * <;> norm_num at *
    · intro t ht
      simp only [run,R,max_eq_left (good i a t ht),max_eq_left (good i b t ht),max_eq_left (good i c t ht)]
      simp [path,e]
  cases g with
  | pos i => exact base i
  | neg i =>
    refine ⟨0,0,0,0,by norm_num,?_⟩
    intro t ht
    simp [run,R,max_eq_right (neg_nonpos.mpr (good i a t ht)),
      max_eq_right (neg_nonpos.mpr (good i b t ht)),max_eq_right (neg_nonpos.mpr (good i c t ht))]
  | diff i j =>
    have := star i j h
    subst j
    simpa [Jet,run,path] using base i

def delta (f : X → ℝ) (A : ℝ → X) (t : ℝ) := f (A t) - f (A (-t))

theorem cancel {A B C : ℝ → X} (base : ∀ g ∈ S, Jet A B C (run g)) (n : Net S f) :
    ∃ r : ℝ, 0 < r ∧ ∀ t : ℝ, 0 < t → t < r →
      delta f A t + delta f B t + delta f C t = 0 := by
  have jet {g} (l : Lin S g) : Jet A B C g := by
    induction l with
    | bias b => exact ⟨b,0,0,0,by norm_num,by simp⟩
    | term g hg w _ ih =>
      obtain ⟨p,x,y,z,sum,h⟩ := base g hg
      obtain ⟨q,i,j,k,total,l⟩ := ih
      refine ⟨w*p+q,w*x+i,w*y+j,w*z+k,?_,?_⟩
      · rw [show w*x+i+(w*y+j)+(w*z+k) = w*(x+y+z)+(i+j+k) by ring,sum,total]; ring
      intro t ht
      obtain ⟨ha,hb,hc⟩ := h t ht
      obtain ⟨la,lb,lc⟩ := l t ht
      simp only [ha,hb,hc,la,lb,lc]
      constructor
      · ring
      constructor <;> ring
  induction n with
  | bias b => exact ⟨1,by norm_num,by simp [delta]⟩
  | unit w l _ ih =>
    obtain ⟨p,x,y,z,sum,h⟩ := jet l
    obtain ⟨a,pa,ha⟩ := localOdd p x
    obtain ⟨b,pb,hb⟩ := localOdd p y
    obtain ⟨c,pc,hc⟩ := localOdd p z
    obtain ⟨d,pd,hd⟩ := ih
    refine ⟨min (1/2) (min a (min b (min c d))),by simp [pa,pb,pc,pd],?_⟩
    intro t ht tr
    simp only [lt_min_iff] at tr
    obtain ⟨t0,ta,tb,tc,td⟩ := tr
    obtain ⟨a1,b1,c1⟩ := h t (by rwa [abs_of_pos ht])
    obtain ⟨a2,b2,c2⟩ := h (-t) (by rwa [abs_neg,abs_of_pos ht])
    specialize hd t ht td
    unfold delta at hd ⊢
    simp only [a1,b1,c1,a2,b2,c2]
    linarith only [hd,congrArg (fun v => w*v) (ha t ht ta),
      congrArg (fun v => w*v) (hb t ht tb),congrArg (fun v => w*v) (hc t ht tc),
      congrArg (fun v => w*t*slope p*v) sum]

theorem lower (n : Net S f) (e : Exact f) : 6 ≤ S.card := by
  by_contra! small
  obtain ⟨d,_,_,_,_,star⟩ := forced n e (by omega)
  have perm : ∀ d : I, ∃ a b c : I, a ≠ d ∧ b ≠ d ∧ c ≠ d ∧ a ≠ b ∧ b ≠ c ∧
      ∀ i : I, i ≠ d →
      (if i=a then (2:ℤ) else -1)+(if i=b then (2:ℤ) else -1)+(if i=c then (2:ℤ) else -1) = 0 := by
    decide
  obtain ⟨a,b,c,ad,bd,cd,ab,bc,part⟩ := perm d
  obtain ⟨r,hr,eq⟩ := cancel (gateJet part star) n
  let t := min r 1 / 3
  have h : 0 < t := by unfold t; have := lt_min hr (by norm_num : (0:ℝ)<1); linarith
  have ht : t < r := by unfold t; linarith [min_le_left r (1:ℝ)]
  have z : t < 1/2 := by unfold t; linarith [min_le_right r (1:ℝ)]
  have val (i j : I) (hi : i ≠ d) (hj : j ≠ d) (ne : j ≠ i) :
      delta f (path d i) t = t := by
    have p := e (path d i t) i (by
      intro k; simp only [path,if_neg hi,if_true]; split_ifs <;> linarith)
    have q := e (path d i (-t)) j (by
      intro k; simp only [path,if_neg hj,if_neg ne]; split_ifs <;> linarith)
    rw [delta,p,q]
    simp [path,hi,hj,ne]
    ring
  specialize eq t h ht
  rw [val a b ad bd (Ne.symm ab),val b a bd ad ab,val c b cd bd bc] at eq
  linarith

def six : Finset Gate := {pos 1,neg 1,pos 3,neg 3,diff 0 1,diff 2 3}
def left (x : X) := run (diff 0 1) x + (run (pos 1) x - run (neg 1) x)
def right (x : X) := run (diff 2 3) x + (run (pos 3) x - run (neg 3) x)
def pool (x : X) := R (left x - right x) + (R (right x) - R (-right x))

theorem pair (a b : ℝ) : R (a-b) + (R b - R (-b)) = max a b := by
  simp only [R,max_def]; split_ifs <;> linarith

theorem works : Exact pool := by
  intro x i h
  have l : left x = max (x 0) (x 1) := pair _ _
  have r : right x = max (x 2) (x 3) := pair _ _
  rw [pool,pair,l,r]
  apply le_antisymm
  · exact max_le (max_le (h 0) (h 1)) (max_le (h 2) (h 3))
  have cases4 : ∀ j : I, j=0 ∨ j=1 ∨ j=2 ∨ j=3 := by decide
  rcases cases4 i with rfl|rfl|rfl|rfl <;> simp [le_max_iff]

theorem built : Net six pool := by
  have r : Lin six right := by
    have a := Lin.term (diff 2 3) (by decide : diff 2 3 ∈ six) 1
      (Lin.term (pos 3) (by decide) 1 (Lin.term (neg 3) (by decide) (-1) (Lin.bias 0)))
    simpa [right,sub_eq_add_neg] using a
  have m : Lin six (fun x => -right x) := by
    have a := Lin.term (diff 2 3) (by decide : diff 2 3 ∈ six) (-1)
      (Lin.term (pos 3) (by decide) (-1) (Lin.term (neg 3) (by decide) 1 (Lin.bias 0)))
    simpa [right,sub_eq_add_neg,add_comm,add_assoc,add_left_comm] using a
  have d : Lin six (fun x => left x - right x) := by
    have a := Lin.term (diff 0 1) (by decide : diff 0 1 ∈ six) 1
      (Lin.term (pos 1) (by decide) 1 (Lin.term (neg 1) (by decide) (-1) m))
    simpa [left,sub_eq_add_neg,add_assoc] using a
  simpa [pool,sub_eq_add_neg] using Net.unit 1 d (Net.unit 1 r (Net.unit (-1) m (Net.bias 0)))

theorem optimum : IsLeast {k : ℕ | ∃ U g, Net U g ∧ Exact g ∧ U.card = k} 6 :=
  ⟨⟨six,pool,built,works,by decide⟩,by rintro k ⟨U,g,n,e,rfl⟩; exact lower n e⟩

#print axioms optimum
end Pool
