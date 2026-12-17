class EcolesController < ApplicationController
  def index
    @ecoles = ecoles_autorisees
  end
  def show
    @ecole = ecoles_autorisees.find(params[:id])
  end
  def new
    @ecole = Ecole.new
  end
  def create 
   @ecole = Ecole.new(ecole_params)
   @ecole.membre = current_membre unless current_membre.admin?
   if @ecole.save 
    redirect_to @ecole
   else
    render :new, status: :unprocessable_entity
   end
  end
  def edit
    @ecole = ecoles_autorisees.find(params[:id])
  end
  def update
    @ecole = ecoles_autorisees.find(params[:id])
    if @ecole.update(ecole_params)
      redirect_to @ecole
    else
      render :edit, status: :unprocessable_entity
    end
  end   
  def a_relancer
    @ecoles = ecoles_autorisees.select(&:a_relancer?)
  end 
  private
  def ecole_params
    attrs = [:nom, :ville, :etape, :motif_perte, :statut, :type_ecole, :cycle, :drena, :nombre_classes, :nombre_enseignants]
    attrs << :membre_id if current_membre.admin?
    params.expect(ecole: attrs)
  end  
  def ecoles_autorisees
    if current_membre.admin?
      Ecole.all
    else
      current_membre.ecoles
    end
  end
end
