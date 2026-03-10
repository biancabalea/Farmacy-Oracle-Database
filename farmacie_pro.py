import tkinter as tk
from tkinter import ttk, messagebox
import oracledb
from datetime import datetime

#configurare baza de date
OWNER_SCHEMA = "farmacie_proiect"
DB_DSN = "localhost/xepdb1"

USER_PHARMACY_MAP = {
    "administrator_general": 0,
    "farmacist_vanzator": 1, "manager_farmacie_1": 1
}

class FarmacieApp:
    def __init__(self, root):
        self.root = root
        self.root.title("Sistem Farmacie")
        self.root.geometry("1000x700")
        self.conn = None
        self.current_user = None
        self.current_pharmacy_id = 1
        self.cart_items = []

        self.med_map = {} 
        self.client_map = {}
        self.presc_map = {}
        self.pharmacy_map = {}

        style = ttk.Style()
        style.theme_use('clam')
        
        self.show_login_screen()

    def get_db_connection(self, user, password):
        try:
            return oracledb.connect(user=user, password=password, dsn=DB_DSN)
        except oracledb.Error as e:
            messagebox.showerror("Eroare Conexiune", f"Nu s-a putut conecta:\n{e}")
            return None

    #pagina login
    def show_login_screen(self):
        for widget in self.root.winfo_children(): widget.destroy()

        frame = ttk.Frame(self.root, padding=40)
        frame.place(relx=0.5, rely=0.5, anchor="center")

        ttk.Label(frame, text="🔐 LOGIN FARMACIE", font=("Arial", 16, "bold")).pack(pady=20)

        ttk.Label(frame, text="Utilizator:").pack(anchor="w")
        self.ent_user = ttk.Entry(frame, width=30)
        self.ent_user.pack(pady=5)
        self.ent_user.insert(0, "farmacist_vanzator") 

        ttk.Label(frame, text="Parola:").pack(anchor="w")
        self.ent_pass = ttk.Entry(frame, show="*", width=30)
        self.ent_pass.pack(pady=5)
        self.ent_pass.insert(0, "ParolaFarmacist123")
        
        self.ent_pass.bind('<Return>', self.do_login)

        ttk.Button(frame, text="Conectare", command=self.do_login).pack(pady=20, fill="x")

    def do_login(self, event=None):
        user = self.ent_user.get()
        self.conn = self.get_db_connection(user, self.ent_pass.get())
        if self.conn:
            self.current_user = user.lower()
            self.current_pharmacy_id = USER_PHARMACY_MAP.get(self.current_user, 1)
            self.show_dashboard()

    def logout(self):
        if self.conn: self.conn.close()
        self.show_login_screen()

    #dashboard principal
    def show_dashboard(self):
        for widget in self.root.winfo_children(): widget.destroy()

        bar = ttk.Frame(self.root, padding=10)
        bar.pack(fill="x")
        loc = "GLOBAL" if self.current_pharmacy_id == 0 else f"Farmacia {self.current_pharmacy_id}"
        ttk.Label(bar, text=f"👤 {self.current_user.upper()} | 📍 {loc}", font=("Bold")).pack(side="left")
        ttk.Button(bar, text="Deconectare", command=self.logout).pack(side="right")

        self.nb = ttk.Notebook(self.root)
        self.nb.pack(fill="both", expand=True, padx=10, pady=10)

        is_admin = "admin" in self.current_user
        is_manager = "manager" in self.current_user or is_admin
        is_farmacist = "farmacist" in self.current_user or is_admin

        # TABURI
        self.tab_search = ttk.Frame(self.nb); self.nb.add(self.tab_search, text="🔍 Căutare Globală")
        self.build_search_tab()

        if is_farmacist:
            self.tab_sale = ttk.Frame(self.nb); self.nb.add(self.tab_sale, text="🛒 Vânzare")
            self.build_sale_tab()
            self.tab_client = ttk.Frame(self.nb); self.nb.add(self.tab_client, text="👤 Clienți")
            self.build_client_tab()
            self.tab_presc = ttk.Frame(self.nb); self.nb.add(self.tab_presc, text="📄 Rețete")
            self.build_prescription_tab()

        if is_manager:
            self.tab_stock = ttk.Frame(self.nb); self.nb.add(self.tab_stock, text="📦 Refacere Stoc")
            self.build_stock_tab()
            lbl_rep = "📊 Rapoarte Globale" if is_admin else "📊 Raport Farmacie"
            self.tab_reports = ttk.Frame(self.nb); self.nb.add(self.tab_reports, text=lbl_rep)
            self.build_reports_tab() 

        if is_admin:
            self.tab_admin = ttk.Frame(self.nb); self.nb.add(self.tab_admin, text="⚙️ Administrare")
            self.build_admin_tab()

    #cautare
    def build_search_tab(self):
        f = ttk.Frame(self.tab_search, padding=10); f.pack(fill="x")
        self.e_src = ttk.Entry(f); self.e_src.pack(side="left", fill="x", expand=True, padx=5)
        self.e_src.bind('<Return>', self.run_search)
        ttk.Button(f, text="Caută Global", command=self.run_search).pack(side="left")
        cols = ("Medicament", "Locație", "Stoc", "Preț", "Categorie")
        self.tree_src = ttk.Treeview(self.tab_search, columns=cols, show="headings")
        for c in cols: self.tree_src.heading(c, text=c)
        self.tree_src.column("Locație", width=200); self.tree_src.column("Stoc", width=80)
        self.tree_src.pack(fill="both", expand=True)

    def run_search(self, event=None):
        for i in self.tree_src.get_children(): self.tree_src.delete(i)
        q = self.e_src.get()
        try:
            cur = self.conn.cursor()
            sort = f"CASE WHEN P.PharmacyID = {self.current_pharmacy_id} THEN 0 ELSE 1 END, P.Name"
            sql = f"""SELECT M.Name, P.Name, S.QuantityOnHand, M.Price, M.Category, P.PharmacyID 
                      FROM {OWNER_SCHEMA}.MEDICINE M JOIN {OWNER_SCHEMA}.STOCK S ON M.MedicineID=S.MedicineID 
                      JOIN {OWNER_SCHEMA}.PHARMACY P ON S.PharmacyID=P.PharmacyID 
                      WHERE UPPER(M.Name) LIKE UPPER(:q) ORDER BY {sort}"""
            cur.execute(sql, q=f"%{q}%")
            for r in cur:
                loc = f"⭐ {r[1]} (Aici)" if r[5] == self.current_pharmacy_id else r[1]
                self.tree_src.insert("", "end", values=(r[0], loc, r[2], r[3], r[4]))
        except: pass

    #vanzare
    def build_sale_tab(self):
        f = ttk.LabelFrame(self.tab_sale, text="Vânzare", padding=10); f.pack(fill="x")
        ttk.Label(f, text="Client:").grid(row=0, column=0); self.cb_cl = ttk.Combobox(f, width=20, state="readonly"); self.cb_cl.grid(row=0, column=1)
        ttk.Button(f, text="🔄", width=3, command=self.load_clients_dropdown).grid(row=0, column=2)
        ttk.Label(f, text="Produs:").grid(row=1, column=0); self.cb_md = ttk.Combobox(f, width=20, state="readonly"); self.cb_md.grid(row=1, column=1)
        self.cb_md.bind("<<ComboboxSelected>>", self.on_m_sel)
        ttk.Label(f, text="Rețetă:").grid(row=1, column=3); self.cb_pr = ttk.Combobox(f, width=15, state="readonly"); self.cb_pr.grid(row=1, column=4)
        self.lbl_inf = ttk.Label(f, text="-"); self.lbl_inf.grid(row=2, column=1); self.lbl_inf.pr=0
        ttk.Label(f, text="Cant:").grid(row=1, column=5); self.sp_q = ttk.Spinbox(f, from_=1, to=99, width=5); self.sp_q.set(1); self.sp_q.grid(row=1, column=6)
        self.sp_q.bind('<Return>', self.add_c)
        ttk.Button(f, text="➕", command=self.add_c).grid(row=1, column=7)
        self.tr_crt = ttk.Treeview(self.tab_sale, columns=("P","C","R","T"), show="headings", height=8); self.tr_crt.pack(fill="both", expand=True)
        for c in ("Produs","Cant","Rețetă","Total"): self.tr_crt.heading(c[0], text=c)
        footer = ttk.Frame(self.tab_sale, padding=10); footer.pack(fill="x")
        self.lbl_tt = ttk.Label(footer, text="TOTAL: 0.00", font="Bold"); self.lbl_tt.pack(side="right", padx=10)
        ttk.Button(footer, text="Finalizează", command=self.fin_s).pack(side="right")
        self.cb_pay = ttk.Combobox(footer, width=10, state="readonly", values=["Card", "Cash"]); self.cb_pay.current(0); self.cb_pay.pack(side="right", padx=5)
        ttk.Label(footer, text="Metoda:").pack(side="right")
        self.load_clients_dropdown(); self.ld_md(); self.ld_pr()

    def load_clients_dropdown(self):
        try:
            cur=self.conn.cursor(); cur.execute(f"SELECT Name, CustomerID FROM {OWNER_SCHEMA}.CUSTOMER")
            self.client_map={f"{n} ({i})":i for n,i in cur}; self.cb_cl['values']=list(self.client_map.keys())
        except: pass
    def ld_md(self):
        try:
            pid = 1 if self.current_pharmacy_id == 0 else self.current_pharmacy_id
            cur=self.conn.cursor(); cur.execute(f"SELECT M.Name, M.MedicineID FROM {OWNER_SCHEMA}.MEDICINE M JOIN {OWNER_SCHEMA}.STOCK S ON M.MedicineID=S.MedicineID WHERE S.PharmacyID={pid}")
            self.med_map={n:i for n,i in cur}; self.cb_md['values']=list(self.med_map.keys())
        except: pass
    def ld_pr(self):
        try:
            cur=self.conn.cursor(); cur.execute(f"SELECT PrescriptionNumber, PrescriptionID FROM {OWNER_SCHEMA}.PRESCRIPTION")
            self.presc_map={n:i for n,i in cur}; self.cb_pr['values']=["--"]+list(self.presc_map.keys()); self.cb_pr.current(0)
        except: pass
    def on_m_sel(self,e):
        try:
            m=self.med_map[self.cb_md.get()]; cur=self.conn.cursor()
            cur.execute(f"SELECT Price FROM {OWNER_SCHEMA}.MEDICINE WHERE MedicineID=:i", i=m); self.lbl_inf.pr=cur.fetchone()[0]
            self.lbl_inf.config(text=f"Preț: {self.lbl_inf.pr}")
        except: pass
    def add_c(self, event=None):
        n=self.cb_md.get(); q=int(self.sp_q.get()); p=self.lbl_inf.pr; t=q*p; pid=self.presc_map.get(self.cb_pr.get())
        if not n: return
        self.cart_items.append({"m":self.med_map[n],"q":q,"p":p,"t":t,"pid":pid})
        self.tr_crt.insert("","end",values=(n,q,pid if pid else "-",t)); self.lbl_tt.config(text=f"TOTAL: {sum(x['t'] for x in self.cart_items)}")
    def fin_s(self):
        if not self.cart_items: return
        pid = 1 if self.current_pharmacy_id == 0 else self.current_pharmacy_id
        pm = self.cb_pay.get()
        try:
            c=self.client_map.get(self.cb_cl.get()); cur=self.conn.cursor(); v=cur.var(int)
            cur.execute(f"INSERT INTO {OWNER_SCHEMA}.SALE (SaleID, PharmacyID, EmployeeID, CustomerID, SaleDate, TotalAmount, PaymentMethod) VALUES ({OWNER_SCHEMA}.seq_sale_id.NEXTVAL, {pid}, 201, :c, SYSDATE, :t, :pm) RETURNING SaleID INTO :r", c=c, t=sum(x['t'] for x in self.cart_items), pm=pm, r=v)
            sid=v.getvalue()[0]
            for i in self.cart_items:
                cur.execute(f"INSERT INTO {OWNER_SCHEMA}.SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID) VALUES ({OWNER_SCHEMA}.seq_saleline_id.NEXTVAL, :s, :m, :q, :p, :t, :pr)", s=sid, m=i['m'], q=i['q'], p=i['p'], t=i['t'], pr=i['pid'])
                cur.execute(f"UPDATE {OWNER_SCHEMA}.STOCK SET QuantityOnHand=QuantityOnHand-:q WHERE MedicineID=:m AND PharmacyID={pid}", q=i['q'], m=i['m'])
            self.conn.commit(); messagebox.showinfo("Ok", "Bon generat!"); self.cart_items=[]; 
            for x in self.tr_crt.get_children(): self.tr_crt.delete(x)
        except Exception as e: self.conn.rollback(); messagebox.showerror("Err",str(e))

    #pagina admin
    def build_admin_tab(self):
        nb = ttk.Notebook(self.tab_admin); nb.pack(fill="both", expand=True, padx=10, pady=10)
        
        #lista angajati
        t_ls = ttk.Frame(nb); nb.add(t_ls, text="Lista Angajați")
        self.tr_emp = ttk.Treeview(t_ls, columns=("Nume","Funcție","Farmacie"), show="headings"); self.tr_emp.pack(fill="both", expand=True)
        for c in ("Nume","Funcție","Farmacie"): self.tr_emp.heading(c, text=c)
        ttk.Button(t_ls, text="Refresh", command=self.ld_emp).pack()

        #adaugare angajat
        t_ae = ttk.Frame(nb); nb.add(t_ae, text="➕ Angajat")
        f1 = ttk.Frame(t_ae, padding=20); f1.pack()
        ttk.Label(f1, text="Nume:").grid(row=0, column=0); self.ae_nm=ttk.Entry(f1); self.ae_nm.grid(row=0, column=1)
        ttk.Label(f1, text="Funcție:").grid(row=1, column=0); self.ae_pos=ttk.Entry(f1); self.ae_pos.grid(row=1, column=1)
        ttk.Label(f1, text="ID Farmacie:").grid(row=2, column=0); self.ae_fid=ttk.Entry(f1); self.ae_fid.grid(row=2, column=1)
        self.ae_fid.bind('<Return>', self.sv_emp)
        ttk.Button(f1, text="Salvează", command=self.sv_emp).grid(row=3, column=1, pady=10)

        #lista medicamente
        t_ml = ttk.Frame(nb); nb.add(t_ml, text="Lista Medicamente")
        self.tr_meds = ttk.Treeview(t_ml, columns=("ID", "Nume", "Categorie", "Preț"), show="headings"); self.tr_meds.pack(fill="both", expand=True)
        for c in ("ID", "Nume", "Categorie", "Preț"): self.tr_meds.heading(c, text=c)
        ttk.Button(t_ml, text="Refresh", command=self.ld_med_adm).pack()

        #adaugare medicament
        t_am = ttk.Frame(nb); nb.add(t_am, text="💊 Medicament")
        f2 = ttk.Frame(t_am, padding=20); f2.pack()
        ttk.Label(f2, text="Nume:").grid(row=0, column=0); self.am_nm=ttk.Entry(f2); self.am_nm.grid(row=0, column=1)
        ttk.Label(f2, text="Cat:").grid(row=1, column=0); self.am_cat=ttk.Entry(f2); self.am_cat.grid(row=1, column=1)
        ttk.Label(f2, text="Prod:").grid(row=2, column=0); self.am_prd=ttk.Entry(f2); self.am_prd.grid(row=2, column=1)
        ttk.Label(f2, text="Preț:").grid(row=3, column=0); self.am_pr=ttk.Entry(f2); self.am_pr.grid(row=3, column=1)
        self.am_pr.bind('<Return>', self.sv_med)
        ttk.Button(f2, text="Salvează", command=self.sv_med).grid(row=4, column=1, pady=10)
        
        self.ld_emp(); self.ld_med_adm()

    def ld_emp(self):
        for i in self.tr_emp.get_children(): self.tr_emp.delete(i)
        try:
            cur=self.conn.cursor()
            cur.execute(f"SELECT E.Name,E.Position,P.Name FROM {OWNER_SCHEMA}.EMPLOYEE E JOIN {OWNER_SCHEMA}.PHARMACY P ON E.PharmacyID=P.PharmacyID ORDER BY P.Name")
            for r in cur: self.tr_emp.insert("","end",values=r)
        except: pass
    def ld_med_adm(self):
        for i in self.tr_meds.get_children(): self.tr_meds.delete(i)
        try:
            cur=self.conn.cursor(); cur.execute(f"SELECT MedicineID, Name, Category, Price FROM {OWNER_SCHEMA}.MEDICINE ORDER BY Name")
            for r in cur: self.tr_meds.insert("","end",values=r)
        except: pass
    def sv_emp(self, event=None):
        try:
            cur=self.conn.cursor()
            cur.execute(f"INSERT INTO {OWNER_SCHEMA}.EMPLOYEE (EmployeeID, PharmacyID, Name, Position, HireDate) VALUES ({OWNER_SCHEMA}.seq_employee_id.NEXTVAL, :p, :n, :pos, SYSDATE)", p=self.ae_fid.get(), n=self.ae_nm.get(), pos=self.ae_pos.get())
            self.conn.commit(); messagebox.showinfo("Ok","Salvat!"); self.ld_emp()
        except Exception as e: messagebox.showerror("Err",str(e))
    def sv_med(self, event=None):
        try:
            cur=self.conn.cursor(); vid=cur.var(int)
            cur.execute(f"INSERT INTO {OWNER_SCHEMA}.MEDICINE (MedicineID, Name, Category, Manufacturer, Price) VALUES ({OWNER_SCHEMA}.seq_medicine_id.NEXTVAL, :n, :c, :p, :pr) RETURNING MedicineID INTO :r", n=self.am_nm.get(), c=self.am_cat.get(), p=self.am_prd.get(), pr=self.am_pr.get(), r=vid)
            mid=vid.getvalue()[0]
            
            cur.execute(f"SELECT PharmacyID FROM {OWNER_SCHEMA}.PHARMACY")
            pharms=cur.fetchall()
            
            if not pharms:
                messagebox.showwarning("Atentie", "Nu exista farmacii! Stocul nu a fost initializat.")
            
            for ph in pharms:
                cur.execute(f"INSERT INTO {OWNER_SCHEMA}.STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel, LastRestockDate) VALUES ({OWNER_SCHEMA}.seq_stock_id.NEXTVAL, :pid, :mid, 0, 10, SYSDATE)", pid=ph[0], mid=mid)
            
            self.conn.commit()
            messagebox.showinfo("Ok","Medicament adaugat si stoc initializat!")
            
            self.ld_med_adm() 
            self.ld_md()      
            self.ld_s()       
            
        except Exception as e: 
            self.conn.rollback(); messagebox.showerror("Err",str(e))

    #clienti/retete/stoc/rapoarte
    def build_client_tab(self):
        f_left = ttk.Frame(self.tab_client, padding=10); f_left.pack(side="left", fill="both", expand=True)
        f_right = ttk.LabelFrame(self.tab_client, text="Adăugare", padding=20); f_right.pack(side="right", fill="y", padx=10, pady=10)
        self.tree_clients = ttk.Treeview(f_left, columns=("ID","Nume","Tel","CNP","Data"), show="headings"); self.tree_clients.pack(fill="both", expand=True)
        for c in ("ID","Nume","Tel","CNP","Data"): self.tree_clients.heading(c, text=c)
        self.tree_clients.column("ID", width=40)
        ttk.Button(f_left, text="Refresh", command=self.load_clients_table).pack()
        ttk.Label(f_right,text="Nume:").grid(row=0,column=0); e1=ttk.Entry(f_right); e1.grid(row=0,column=1)
        ttk.Label(f_right,text="Tel:").grid(row=1,column=0); e2=ttk.Entry(f_right); e2.grid(row=1,column=1)
        ttk.Label(f_right,text="CNP:").grid(row=2,column=0); e3=ttk.Entry(f_right); e3.grid(row=2,column=1)
        ttk.Label(f_right,text="Data(YYYY-MM-DD):").grid(row=3,column=0); e4=ttk.Entry(f_right); e4.grid(row=3,column=1)
        def sv(event=None):
            try:
                cur=self.conn.cursor(); cur.execute(f"INSERT INTO {OWNER_SCHEMA}.CUSTOMER (CustomerID, Name, Phone, Identifier, DOB) VALUES ({OWNER_SCHEMA}.seq_customer_id.NEXTVAL, :n, :p, :c, :d)", n=e1.get(), p=e2.get(), c=e3.get(), d=datetime.strptime(e4.get(),"%Y-%m-%d"))
                self.conn.commit(); messagebox.showinfo("Ok","Salvat!"); self.load_clients_table(); self.load_clients_dropdown(); e1.delete(0,'end'); e3.delete(0,'end')
            except: pass
        e4.bind('<Return>', sv)
        ttk.Button(f_right,text="Save",command=sv).grid(row=4,column=1)
        self.load_clients_table()

    def load_clients_table(self):
        for i in self.tree_clients.get_children(): self.tree_clients.delete(i)
        try:
            cur = self.conn.cursor(); cur.execute(f"SELECT CustomerID, Name, Phone, Identifier, DOB FROM {OWNER_SCHEMA}.CUSTOMER ORDER BY Name")
            for r in cur: self.tree_clients.insert("", "end", values=(r[0], r[1], r[2], r[3], r[4].strftime("%Y-%m-%d")))
        except: pass

    def build_reports_tab(self):
        f_top = ttk.Frame(self.tab_reports, padding=10); f_top.pack(fill="x")
        btn_txt = "Istoric Global" if self.current_pharmacy_id == 0 else "Istoric Farmacie"
        ttk.Button(f_top, text=f"🔄 {btn_txt}", command=self.gen_report).pack(side="left")
        self.tree_rep = ttk.Treeview(self.tab_reports, columns=("ID","Data","Farmacie","Angajat","Total","Metoda"), show="headings"); self.tree_rep.pack(fill="both", expand=True, padx=10, pady=5)
        for c in ("ID","Data","Farmacie","Angajat","Total","Metoda"): self.tree_rep.heading(c, text=c)
        self.lbl_stat = ttk.Label(self.tab_reports, text="Total: 0.00", font="Bold"); self.lbl_stat.pack(pady=10)

    def gen_report(self):
        for i in self.tree_rep.get_children(): self.tree_rep.delete(i)
        try:
            cur = self.conn.cursor(); where_cl = f"WHERE S.PharmacyID = {self.current_pharmacy_id}" if self.current_pharmacy_id != 0 else ""
            sql = f"""SELECT S.SaleID, S.SaleDate, P.Name, E.Name, S.TotalAmount, S.PaymentMethod FROM {OWNER_SCHEMA}.SALE S JOIN {OWNER_SCHEMA}.PHARMACY P ON S.PharmacyID = P.PharmacyID LEFT JOIN {OWNER_SCHEMA}.EMPLOYEE E ON S.EmployeeID = E.EmployeeID {where_cl} ORDER BY S.SaleDate DESC"""
            cur.execute(sql); tot = 0
            for r in cur: self.tree_rep.insert("", "end", values=(r[0], r[1].strftime("%Y-%m-%d %H:%M"), r[2], r[3] if r[3] else "-", r[4], r[5])); tot += r[4]
            self.lbl_stat.config(text=f"Total: {tot:.2f} RON")
        except: pass

    def build_prescription_tab(self):
        f=ttk.Frame(self.tab_presc, padding=20); f.pack()
        ttk.Label(f,text="Doctor:").grid(row=0,column=0); e1=ttk.Entry(f); e1.grid(row=0,column=1)
        ttk.Label(f,text="Pacient:").grid(row=1,column=0); e2=ttk.Entry(f); e2.grid(row=1,column=1)
        ttk.Label(f,text="Nr:").grid(row=2,column=0); e3=ttk.Entry(f); e3.grid(row=2,column=1)
        ttk.Label(f,text="Exp:").grid(row=3,column=0); e4=ttk.Entry(f); e4.grid(row=3,column=1)
        def sv(event=None):
            try:
                cur=self.conn.cursor(); cur.execute(f"INSERT INTO {OWNER_SCHEMA}.PRESCRIPTION (PrescriptionID, DoctorName, IssueDate, ExpirationDate, PatientName, PrescriptionNumber) VALUES ({OWNER_SCHEMA}.seq_prescription_id.NEXTVAL, :d, SYSDATE, :e, :p, :n)", d=e1.get(), e=datetime.strptime(e4.get(),"%Y-%m-%d"), p=e2.get(), n=e3.get())
                self.conn.commit(); messagebox.showinfo("Ok","Salvat!"); self.ld_pr()
            except: pass
        e4.bind('<Return>', sv)
        ttk.Button(f,text="Save",command=sv).grid(row=4,column=1)

    def build_stock_tab(self):
        f=ttk.Frame(self.tab_stock, padding=20); f.pack()
        ttk.Label(f,text="Medicament:").grid(row=0,column=0); self.cb_stk_mgr=ttk.Combobox(f); self.cb_stk_mgr.grid(row=0,column=1)
        ttk.Label(f,text="Cantitate (+):").grid(row=1,column=0); en=ttk.Entry(f); en.grid(row=1,column=1)
        def up_s(event=None):
            pid = 1 if self.current_pharmacy_id == 0 else self.current_pharmacy_id
            try:
                cur=self.conn.cursor(); cur.execute(f"SELECT MedicineID FROM {OWNER_SCHEMA}.MEDICINE WHERE Name=:n",n=self.cb_stk_mgr.get()); mid=cur.fetchone()[0]
                cur.execute(f"UPDATE {OWNER_SCHEMA}.STOCK SET QuantityOnHand=QuantityOnHand+:q WHERE MedicineID=:m AND PharmacyID={pid}",q=int(en.get()),m=mid)
                self.conn.commit(); messagebox.showinfo("Ok","Updatat!")
            except Exception as e: messagebox.showerror("Err",str(e))
        en.bind('<Return>', up_s)
        ttk.Button(f,text="Update",command=up_s).grid(row=2,column=1)
        self.ld_s()

    def ld_s(self):
        try: cur=self.conn.cursor(); cur.execute(f"SELECT Name FROM {OWNER_SCHEMA}.MEDICINE"); self.cb_stk_mgr['values']=[r[0] for r in cur]
        except: pass

if __name__ == "__main__":
    root = tk.Tk()
    app = FarmacieApp(root)
    root.mainloop()